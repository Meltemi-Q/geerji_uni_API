 # 统一入口(5000)云端部署与校验记录 - 2025-10-13

 ## 环境探测
 ```bash
 # 远端基础信息（Ubuntu 22.04, Python 3.10, MySQL 8.0）
 uname -a; whoami; cat /etc/os-release | sed -n '1,6p'
 python3 --version; pip --version
 mysql -V
 ```

 ## 部署与依赖
 ```bash
 # 目录
 mkdir -p /opt/geerji/api_5000/app/{server,rehab_data,reports}

 # Python venv + 依赖
 apt-get update -y && apt-get install -y python3-venv
 python3 -m venv /opt/geerji/api_5000/venv
 /opt/geerji/api_5000/venv/bin/python -m pip install --upgrade pip
 /opt/geerji/api_5000/venv/bin/pip install \
   Flask==2.3.3 Flask-Cors==4.0.0 mysql-connector-python==8.3.0 gunicorn==20.1.0

 # 上传应用
 /opt/geerji/api_5000/app/api.py  ← 已上传
 ```

 ## 数据库迁移
 ```bash
 # 上传迁移SQL
 /opt/geerji/api_5000/app/database/rehab_migration_001.sql
 /opt/geerji/api_5000/app/database/rehab_migration_002.sql

 # 执行（避免明文密码，二选一）
 # 方案A：使用环境变量
 # export MYSQL_PW=********
 mysql -u nirs_program -p"$MYSQL_PW" -D nir_system < rehab_migration_001.sql
 mysql -u nirs_program -p"$MYSQL_PW" -D nir_system < rehab_migration_002.sql
 # 方案B：使用 /root/.my.cnf（推荐）
 # cat ~/.my.cnf <<EOF
 # [client]\nuser=nirs_program\npassword=********\n
 # EOF
 # mysql -D nir_system < rehab_migration_001.sql
 # mysql -D nir_system < rehab_migration_002.sql
 # 结果: OK（创建/存在）
 ```

 ## 5050端口临时验证（避免占用5000）
 ```bash
 nohup /opt/geerji/api_5000/venv/bin/gunicorn -w 2 -b 0.0.0.0:5050 \
   api:app --chdir /opt/geerji/api_5000/app \
   >/opt/geerji/api_5000/app/server/gunicorn-5050.out 2>&1 &

 # 健康校验
 curl -sS http://127.0.0.1:5050/api/rehab/stats
 # 返回:
 # {"success":true,"message":"统计成功","data":{"sessions":0,"fnirs_records":0,"motion_records":0}}
 ```

 ## 功能模拟测试（云端）
 ```python
 # 通过Python stdlib发起请求，避免curl转义问题
 # 1) 身份解析
 # POST /api/identity/resolve
 body = {
   "id_type":"external_patient_id_5002",
   "id_value":"P_CLOUD_001",
   "create_if_missing":true,
   "name":"云端用户A","age":28,"gender":"男"
 }
 # 返回: {"success":true, "message":"解析成功", "data":{"user_id":43}}

 # 2) 会话开始
 # POST /api/rehab/session/start
 body = {"user_id":43, "manufacturer":"golgi"}
 # 返回: {"success":true, "message":"会话已开始", "data":{"session_id":1, "session_uuid":"S_..."}}

 # 3) 统计确认
 # GET /api/rehab/stats
 # 返回: {"success":true, "data":{"sessions":1,"fnirs_records":0,"motion_records":0}}
 ```

 ## 方案2：切换到5000端口
 ```bash
 # 释放5000端口（原有 python pid=903）
 # 使用Python解析ss输出并优雅停止
 python3 - <<'PY'
 import subprocess, re, os, time
 out = subprocess.check_output(['ss','-ltnp'], text=True)
 m = re.search(r'LISTEN.*:5000 .*pid=(\d+)', out)
 if m:
   pid=int(m.group(1)); os.kill(pid, 15); time.sleep(1)
   try: os.kill(pid, 9)
   except ProcessLookupError: pass
 PY

 # 启动Gunicorn@5000
 nohup /opt/geerji/api_5000/venv/bin/gunicorn -w 2 -b 0.0.0.0:5000 \
   api:app --chdir /opt/geerji/api_5000/app \
   >/opt/geerji/api_5000/app/server/gunicorn-5000.out 2>&1 &

 # 校验
 curl -sS http://127.0.0.1:5000/api/rehab/stats
 # 返回: {"success":true,"data":{"sessions":1,"fnirs_records":0,"motion_records":0}}
 ```

 ## 结论
 - 应用已在5000端口运行（Gunicorn），数据库迁移完成且表可用。
 - 身份解析与会话开始在云端实测成功，统计接口返回符合预期。
 - 后续可按需开放对外访问（安全组/Nginx）与添加系统服务（systemd）以守护进程。
