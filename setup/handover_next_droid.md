 # 交接与注意事项（给下一位 Droid）

 更新时间：2025-10-14

## 背景与现状
 - 目标：统一 5000 端口为 API 入口，兼容 5002 上传，新增康复链路（identity/session/upload/report）。
 - 进度：M0–M4 完成（迁移/接口/本地与云端冒烟/生产化运维）。M5 起先做客户端(PySide)改造，再小程序。
 - 域名：api.meltemi.fun（Cloudflare 橙云）→ Nginx:80 → 127.0.0.1:5000 → Gunicorn → Flask → MySQL 8.0。

## 全流程概览（M0→M4）
- M0 数据库就绪：创建 nir_system；账号 nirs_program；验证连通。
- M1 表结构：identity_bindings、rehab_sessions、rehab_fnirs_records、rehab_motion_records；M2 扩展 rehab_session_reports。
- M2 后端API：/api/identity/resolve、/api/rehab/session/start|finish、/api/rehab/upload/data、/api/rehab/report/upload、/api/rehab/sessions、/api/rehab/stats；兼容入口 /api/upload/data。
- M3 本地 & 云端冒烟：兼容+康复+旧接口链路全部通过；样例已保存到 setup/samples/。
- M4 运维上线：systemd geerji-5000、logrotate、Nginx 80→127.0.0.1:5000，Cloudflare 橙云直达；域名/HTTPS 实测通过。

## 环境与路径（云端）
 - 应用目录：/opt/geerji/api_5000/app
 - 虚拟环境：/opt/geerji/api_5000/venv
 - 数据目录：rehab_data/YYYY-MM-DD/、reports/<user_id>/（相对 app）
 - systemd：geerji-5000.service（127.0.0.1:5000）
 - Nginx：/etc/nginx/sites-available/meltemi.fun（已含 listen 80 与反代到 5000）

 ## 可点击的接口
 参见：setup/accessible_endpoints_20251013.md（含 GET 链接与 curl POST 示例）。

 ## 常用运维操作
 ```bash
 # 服务状态
 systemctl status geerji-5000 --no-pager
 curl -sS https://api.meltemi.fun/api/rehab/stats

 # 重启后端
 systemctl restart geerji-5000 && systemctl is-active geerji-5000

 # 检查 Nginx 并重载
 nginx -t && systemctl reload nginx
 ```

 ## 冒烟/脚本
 - 一键域名冒烟：server/domain_smoke.sh、server/domain_smoke_legacy.sh
 - 快速探活（本地运行）：setup/scripts/cloud_5000_smoke_quick.sh

 ## 安全与密码（务必遵守）
 - 不在文档或仓库中写入明文密码；使用占位符 <PASSWORD> 或环境变量（如 MYSQL_PW），或 ~/.my.cnf。
 - SSH 建议改为密钥登录（替代 plink -pw）。如需密码，仅在本地环境变量中暂存，勿提交。
 - 发现的明文：已清理文档中的密码占位。如需进一步清理代码默认密码（apply_rehab_migration.py / verify_mysql_rehab_schema.py / unified_api_5003/config.py），请先征求确认再改为读取环境变量。

## 历史关键命令与配置片段（方便追溯）
```bash
# Gunicorn（临时与常驻）
nohup /opt/geerji/api_5000/venv/bin/gunicorn -w 2 -b 0.0.0.0:5050 api:app --chdir /opt/geerji/api_5000/app >/opt/geerji/api_5000/app/server/gunicorn-5050.out 2>&1 &
nohup /opt/geerji/api_5000/venv/bin/gunicorn -w 2 -b 0.0.0.0:5000 api:app --chdir /opt/geerji/api_5000/app >/opt/geerji/api_5000/app/server/gunicorn-5000.out 2>&1 &

# systemd 单元
[Service]
WorkingDirectory=/opt/geerji/api_5000/app
ExecStart=/opt/geerji/api_5000/venv/bin/gunicorn -w 2 -b 127.0.0.1:5000 api:app
Restart=always

# Nginx 反代（meltemi.fun）
server {
  listen 80;
  server_name meltemi.fun www.meltemi.fun api.meltemi.fun;
  location / { proxy_pass http://127.0.0.1:5000; include proxy_params; }
}
```

## 新会话提示词（直接粘贴给新Droid）
1) 请阅读并熟悉以下文件：
   - setup/handover_next_droid.md（本文件）
   - setup/accessible_endpoints_20251013.md（对外可点接口与POST示例）
   - setup/M4_ops_20251014.md（运维上线记录）
   - setup/cloud_deploy_5000_runbook.md（云端部署步骤）
2) 先用脚本快速验证域名链路：
   - 服务器：bash /opt/geerji/api_5000/app/server/domain_smoke.sh && bash /opt/geerji/api_5000/app/server/domain_smoke_legacy.sh
   - 本地：bash api_services/setup/scripts/cloud_5000_smoke_quick.sh
3) 若需远程操作，请按 quick_start_and_remote_ops.md 设置 plink/pscp 环境变量后执行。


 ## 常见坑与注意
 - curl JSON 报文在 shell 中需严格引用；多次出现 “Could not resolve host: application” 源于引号缺失。
 - printf 写入“%PDF-1.4”时需转义或用 printf "%s"；否则报 invalid format character。
 - 127.0.0.1 指向本机；请使用域名验证外网链路；根路径“/”未定义会 404。

 ## 下一步（按计划）
 - M5 客户端(PySide)：切 API 基址到 5000、请求头（X-Device-Id/X-Instance-Id/X-App-Type/X-Mode）、适配 /api/identity/resolve 与 /api/rehab/*。
 - M6 小程序双二维码：scene 解析与模式跳转；其余按计划文档。

 ## 文档更新约定
 - 每次远程变更、发布、冒烟后，均补充到 setup/ 目录下相应 runbook/样例/清单文件，并在计划文档标记勾选。
