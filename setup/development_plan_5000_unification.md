 # 统一入口（5000端口）改造与联调闭环开发计划

 更新时间：2025-10-09

 目标：以5000为统一API入口，融合康复SDK所需结构与5002兼容能力，先本地打通模拟，再上云联测，最终完成小程序/客户端/康复系统全链路闭环，不影响既有小程序与客户端功能。

 参考文档：
 - 需求与结构梳理：api_services/setup/rehab_requirements_5000_5002.md
 - 小程序双二维码接入：api_services/setup/wechat_miniprogram_qr_guide.md

 ---

 ## 里程碑与阶段任务

### M0. 数据库启动与校验（新增）
- [x] 启动MySQL服务
  - 方案A（Docker，推荐开发环境）：
    - docker compose -f api_services/setup/docker-compose.mysql.yml up -d
    - 初始账号：db=nir_system, user=nirs_program, pass=<PASSWORD, 使用环境变量或~/.my.cnf> , port=3306
  - 方案B（本机服务）：
    - Windows：服务管理或命令行 net start MySQL80 / sc start MySQL80
    - Linux：systemctl start mysqld
- [x] 确认账号/库：host=localhost, db=nir_system, user=nirs_program（或按环境变量 DB_* 覆盖）
- [x] 本地快速校验脚本：
  - 迁移：python api_services/mini_program_5000/database/apply_rehab_migration.py
  - 校验：python api_services/mini_program_5000/database/verify_mysql_rehab_schema.py

验收标准：可连接数据库；四表存在；具备基本写入/查询权限。（已完成）

### M1. 数据层改造（5000/MySQL）
 - [x] 执行DDL（新增表，不改现有users/reports）：
   - identity_bindings（统一身份绑定表：id_type∈id_card|mp_openid|qr_token|external_patient_id_5002）
   - rehab_sessions（会话）
   - rehab_fnirs_records（fNIRS文件落地记录）
   - rehab_motion_records（运动文件落地记录）
   - 详见：rehab_requirements_5000_5002.md 第4节
 - [x] 建立最小权限账号（仅INSERT/SELECT/UPDATE对新增表）
 - [x] 预留索引与容量评估（file_path长度、JSON字段校验）

验收标准：四表创建成功，外键/唯一键约束正确，写入/查询样例通过。（已完成：rehab_migration_001.sql + verify_mysql_rehab_schema.py）

### M2. 5000 API 扩展（仅新增路由，兼容5002，不改现有）
 - [x] 新增 /api/identity/resolve：入参{id_type,id_value,create_if_missing,name,age,gender}，出参{user_id}
 - [x] 新增 /api/rehab/session/start、/api/rehab/session/finish
 - [x] 新增 /api/rehab/upload/data（接受5002字段：data_type/manufacturer/patient_info + 文件）
 - [x] 新增 /api/rehab/sessions、/api/rehab/stats（查询只读）
 - [x] 兼容入口：POST /api/upload/data → 内部转发到 /api/rehab/upload/data（可开关）
 - [x] 统一请求头采集：X-Device-Id, X-Instance-Id, X-Session-Id, X-App-Type(vue|pyside|miniapp), X-Mode(rehab|client)
 - [x] 文件落地目录：mini_program_5000/rehab_data/YYYY-MM-DD/

验收标准：本地跑起后，curl用例全部200/预期字段齐全；既有 /api/user/* 与 /api/report/* 行为不变。（已完成：setup/local_api_smoketest_full.py 全量覆盖 register/info/save/list/latest/download + rehab + 兼容入口）

### M3. 本地模拟与自动化用例
 - [x] 本地MySQL连接通过，新增表写入/查询校验
 - [x] 模拟身份解析：
   ```bash
   curl -X POST http://localhost:5000/api/identity/resolve \
     -H "Content-Type: application/json" \
     -d '{"id_type":"external_patient_id_5002","id_value":"P001","create_if_missing":true,"name":"张三","age":30,"gender":"男"}'
   ```
 - [x] 启动会话：
   ```bash
   curl -X POST http://localhost:5000/api/rehab/session/start \
     -H "Content-Type: application/json" \
     -d '{"user_id":1,"manufacturer":"golgi","data_version":"v2.2.0"}'
   ```
 - [x] 上传motion：
   ```bash
   curl -X POST http://localhost:5000/api/rehab/upload/data \
     -H "X-App-Type: miniapp" -H "X-Mode: rehab" \
     -F "data_type=motion" -F "manufacturer=kanglian" \
     -F "session_id=1" \
     -F "motion_file=@sample_motion.mat" \
     -F "patient_info={\"patient_id\":\"P001\"}"
   ```
 - [x] 上传fnirs（同上，改为 data_type=fnirs, fnirs_file=@xxx.mat）
 - [x] 完成会话：
   ```bash
   curl -X POST http://localhost:5000/api/rehab/session/finish -H "Content-Type: application/json" -d '{"session_id":1}'
   ```
 - [x] 查询统计：GET /api/rehab/stats

验收标准：所有用例成功；rehab_data落盘存在；四表入库正确；headers被采集。（已完成：setup/local_api_smoketest.py）

 ### M4. 上云与灰度
 - [x] 云服务器部署5000服务（生产/测试环境分离，ENV标记）
 - [x] 数据库迁移脚本上云执行（只新增四表）
 - [x] 业务域名白名单配置（小程序）
 - [x] 运维稳态上线：systemd守护与自启（geerji-5000）、日志轮转（logrotate）、Nginx警告修复与80端口反代5000
 - [ ] 压测与熔断限流基线（上传100MB以内）

 验收标准：云端 /health 正常；域名 https://api.meltemi.fun/api/rehab/stats 返回200；systemd enabled/active；SLA基线满足。
 
 已完成说明：
 - 参见 setup/cloud_deploy_5000_runbook.md（Gunicorn@5000 运行、DDL 执行成功、/api/rehab/stats 返回正常）。
 - 参见 setup/samples/cloud_full_smoketest_domain_20251013.md（经域名 Cloudflare→Nginx→5000 的全链路冒烟成功）。
 - 参见 setup/accessible_endpoints_20251013.md（可访问接口清单，域名侧联通已就绪）。
  - 参见 setup/M4_ops_20251014.md（systemd+logrotate+Nginx 警告修复与验证）。

 ### M5. 客户端(PySide)改造（顺序前置）
 - [ ] 配置 API 基址切换为5000统一入口；保留5002兼容开关作为回退
 - [ ] 启动时生成/持久化 device_id，进程生成 instance_id；请求头统一带上
 - [ ] 适配 /api/identity/resolve 与 /api/rehab/* 接口

 验收标准：本地/云端均可上传与查询；兼容开关回退可用。

 ### M6. 小程序联测（双二维码）
 - [ ] 生成两张固定码：scene=mode=rehab / scene=mode=client（见QR文档）
 - [ ] 入口页解析 scene，设置 apiBase=云端5000，跳转到对应页面
 - [ ] 发起身份解析、会话开始、数据上传（可先模拟JSON）

 验收标准：两张码切换模式正常；请求全部走5000；设备/实例头上报正确。

 ### M7. 康复系统(Vue)改造
 - [ ] 配置 API 基址切换为5000统一入口；
 - [ ] 入口支持模式（rehab）并上报头；
 - [ ] 适配会话/上传接口与错误处理（断网重试、进度）。

 验收标准：可用rehab上传流程；UI状态与后台结果一致。

 ### M8. 端到端闭环与回归
 - [ ] E2E：身份解析→会话开始→motion+fnirs上传→会话结束→统计查询→报告链路不受影响
 - [ ] 回归：/api/user/*、/api/report/* 原有小程序流程全部通过
 - [ ] 异常场景：大文件、缺参、网络波动、重复上报（幂等以session_id约束）

 验收标准：E2E样例用例100%通过；原有功能零回归。

 ---

 ## 任务细化与负责人（示例）
 - [ ] SQL迁移脚本与执行（Owner: DB）
 - [ ] 5000新增API骨架与文件落地（Owner: Backend）
 - [ ] 兼容入口与头采集中间件（Owner: Backend）
 - [ ] 本地自动化脚本与样例文件准备（Owner: QA）
 - [ ] 云端部署与白名单（Owner: Ops）
 - [ ] 小程序入口页解析与联测（Owner: Miniapp）
 - [ ] 客户端适配（Owner: Client）
 - [ ] 康复系统适配（Owner: Web）
 - [ ] E2E与回归报告（Owner: QA）

 ---

 ## 风险与回滚
 - 风险：文件大小/并发导致磁盘或带宽压力；字段兼容差异；云端白名单遗漏。
 - 措施：上传大小限制100MB；错误码与重试策略；灰度流量；保留5002回退开关。
 - 回滚：仅DROP新增四表、关闭兼容入口，原有 users/reports 与接口不受影响。

 ---

 ## Definition of Done（整体）
 - 5000端新增表与接口上线且监控正常；
 - 本地与云端均可完成“身份解析—会话—上传—统计”的闭环；
 - 小程序两码切模式成功；客户端/康复系统完成切换并通过E2E；
 - 既有小程序用户与报告相关功能零回归、日志与审计字段完整。
