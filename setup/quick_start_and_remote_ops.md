 # 快速启动与远程操作提示词（Cheat Sheet）

 更新时间：2025-10-14

 ## 本地快速启动（5000）
 ```bash
 # 进入项目根目录
 cd D:/Programs/golgi/geerji_all/api_services/mini_program_5000
 # 启动（示例）
 set FLASK_ENV=production
 python api.py
 # 或使用 gunicorn（Linux）
 venv/bin/gunicorn -w 2 -b 127.0.0.1:5000 api:app
 ```

 ## 常用接口（可直接点）
 - 统计：https://api.meltemi.fun/api/rehab/stats
 - 用户信息示例：https://api.meltemi.fun/api/user/info?user_id=47
 - 报告列表示例：https://api.meltemi.fun/api/report/list?user_id=47
 - 报告下载示例（会下载）：https://api.meltemi.fun/api/report/download?report_id=28

 ## 云端远程（Windows PowerShell + PuTTY）
 ```powershell
 # 1) 远程执行命令
 plink -ssh -l root -pw "<PASSWORD>" 36.134.11.254 "ss -ltnp | grep ':5000' || true"

 # 2) 远程传文件
 pscp -pw "<PASSWORD>" .\some\local\file root@36.134.11.254:/opt/geerji/api_5000/app/

 # 3) 重启后端服务（systemd）
 plink -ssh -l root -pw "<PASSWORD>" 36.134.11.254 "systemctl restart geerji-5000 && systemctl is-active geerji-5000"

 # 4) Nginx 检查
 plink -ssh -l root -pw "<PASSWORD>" 36.134.11.254 "nginx -t && systemctl reload nginx"
 ```

 ## 一键域名冒烟（云端）
 ```bash
 # 在服务器上：
 bash /opt/geerji/api_5000/app/server/domain_smoke.sh
 bash /opt/geerji/api_5000/app/server/domain_smoke_legacy.sh
 # 本地快速探活：
 bash api_services/setup/scripts/cloud_5000_smoke_quick.sh
 ```

 ## 常用POST示例（可粘贴执行）
 ```bash
 BASE=https://api.meltemi.fun
 curl -sS -H "Content-Type: application/json" -X POST \
   --data '{"id_type":"external_patient_id_5002","id_value":"P_LOCAL_001","create_if_missing":true,"name":"本地示例","age":30,"gender":"男"}' \
   "$BASE/api/identity/resolve"
 ```
