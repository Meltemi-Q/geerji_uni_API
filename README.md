 # Geerji Unified API (Port 5000)

统一 5000 端口为 API 入口，融合康复链路（identity/session/upload/report）与既有用户/报告接口，保留与 5002 的兼容上传能力。

## 功能概览
- 统一身份解析：`POST /api/identity/resolve`（支持 external_patient_id_5002 等类型）
- 会话管理：`POST /api/rehab/session/start|finish`、`GET /api/rehab/sessions`、`GET /api/rehab/stats`
- 数据上传：`POST /api/rehab/upload/data`（康复入口）与 `POST /api/upload/data`（兼容入口）
- 会话报告上传：`POST /api/rehab/report/upload`
- 旧接口保留：`/api/user/*`、`/api/report/*`（不破坏既有小程序/客户端流程）

## 架构与位置
- 域名链路：Cloudflare → Nginx:80 → 127.0.0.1:5000 → Gunicorn → Flask → MySQL 8.0
- 主要文件：
  - `api/ api.py` 后端主程序（Flask）
  - `migrations/ rehab_migration_001.sql`、`rehab_migration_002.sql` 表结构（identity_bindings、rehab_sessions、rehab_fnirs_records、rehab_motion_records、rehab_session_reports）
  - `setup/` 部署与运维文档、可点击接口清单、冒烟样例与脚本

## 快速开始
### 本地依赖
```bash
pip install -r requirements.txt
```

### 本地运行（开发）
```bash
export FLASK_ENV=production
python api/api.py
# 或（Linux）
# venv/bin/gunicorn -w 2 -b 127.0.0.1:5000 api:app -c ./gunicorn.conf.py
```

### 数据库迁移（仅新增表）
```bash
# 推荐使用 ~/.my.cnf 管理账号，避免明文口令
mysql -D nir_system < migrations/rehab_migration_001.sql
mysql -D nir_system < migrations/rehab_migration_002.sql
```

### 云端快速冒烟（域名）
```bash
bash setup/scripts/cloud_5000_smoke_quick.sh
# 依次验证：stats → identity.resolve → session.start → session.finish → stats
```

## 常用接口（示例）
- 统计：`GET https://api.meltemi.fun/api/rehab/stats`
- 会话列表：`GET https://api.meltemi.fun/api/rehab/sessions?user_id={uid}`
- 身份解析：`POST https://api.meltemi.fun/api/identity/resolve`
- 兼容上传：`POST https://api.meltemi.fun/api/upload/data`
- 康复上传：`POST https://api.meltemi.fun/api/rehab/upload/data`
- 报告上传：`POST https://api.meltemi.fun/api/rehab/report/upload`
- 旧接口（不破坏）：`/api/user/register|info`、`/api/report/save|list|latest|download`

更多细节、命令与样例：
- `setup/accessible_endpoints_20251013.md`（可点击链接、POST curl 样例）
- `setup/cloud_deploy_5000_runbook.md`（部署与切换记录）
- `setup/samples/`（域名全链路冒烟返回）
- `setup/M4_ops_20251014.md`（systemd+logrotate+Nginx 修复）

## 运维与安全
- 推荐使用 systemd 守护（示例：geerji-5000.service）与 logrotate 日志轮转
- 不在仓库中保存明文口令；使用环境变量或 `~/.my.cnf`
- Nginx 反代至 127.0.0.1:5000，Cloudflare 代理域名访问

## 目录结构
```
geerji_uni_api_export/
├── api/
│   └── api.py
├── migrations/
│   ├── rehab_migration_001.sql
│   └── rehab_migration_002.sql
├── setup/
│   ├── accessible_endpoints_20251013.md
│   ├── cloud_deploy_5000_runbook.md
│   ├── development_plan_5000_unification.md
│   ├── handover_next_droid.md
│   ├── M4_ops_20251014.md
│   ├── prompts_next_droid.md
│   ├── quick_start_and_remote_ops.md
│   ├── samples/
│   │   ├── cloud_full_smoketest_domain_20251013.md
│   │   └── cloud_full_smoketest_domain_legacy_20251013.md
│   └── scripts/
│       └── cloud_5000_smoke_quick.sh
└── requirements.txt
```

## 许可与贡献
- 若需开源许可与贡献规范，请在创建仓库后补充 LICENSE 与 CONTRIBUTING。
