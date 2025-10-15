 # 统一入口可访问接口清单（含可点击链接与POST示例）- 2025-10-13

 域名经 Cloudflare 代理到服务器 Nginx(80) → 后端 127.0.0.1:5000；根路径“/”未定义会返回 404，需访问具体 API 路由。

 ## 直接可点击（GET）
 - 康复统计（通用检查）
   - https://api.meltemi.fun/api/rehab/stats
 - 康复会话列表（示例 user_id=46）
   - https://api.meltemi.fun/api/rehab/sessions?user_id=46
 - 旧接口 - 用户信息（示例 user_id=47）
   - https://api.meltemi.fun/api/user/info?user_id=47
 - 旧接口 - 报告列表（示例 user_id=47）
   - https://api.meltemi.fun/api/report/list?user_id=47
 - 旧接口 - 最新报告（示例 user_id=47）
   - https://api.meltemi.fun/api/report/latest?user_id=47
 - 旧接口 - 报告下载（示例 report_id=28，会直接下载文件）
   - https://api.meltemi.fun/api/report/download?report_id=28

 说明：以上示例 user_id/report_id 均来自已完成的域名冒烟记录，可直接点击验证链路。

 ## 需要 POST 的接口（浏览器不可直接点击，附 curl 示例）

 - 身份解析：/api/identity/resolve
 ```bash
 curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"id_type":"external_patient_id_5002","id_value":"P_DOMAIN_003","create_if_missing":true,"name":"域名冒烟3","age":32,"gender":"女"}' \
   https://api.meltemi.fun/api/identity/resolve
 ```

 - 开始会话：/api/rehab/session/start
 ```bash
 curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"user_id":46,"manufacturer":"golgi"}' \
   https://api.meltemi.fun/api/rehab/session/start
 ```

 - 结束会话：/api/rehab/session/finish（示例 session_id=4）
 ```bash
 curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"session_id":4}' \
   https://api.meltemi.fun/api/rehab/session/finish
 ```

 - 兼容入口上传（运动数据）：/api/upload/data（multipart）
 ```bash
 printf "MAT_MOTION" >/tmp/m.mat
 curl -sS -F data_type=motion -F manufacturer=kanglian -F session_id=4 \
   -F motion_file=@/tmp/m.mat \
   https://api.meltemi.fun/api/upload/data
 ```

 - 康复上传（fNIRS 数据）：/api/rehab/upload/data（multipart）
 ```bash
 printf "MAT_FNIRS" >/tmp/f.mat
 curl -sS -F data_type=fnirs -F manufacturer=golgi -F session_id=4 \
   -F fnirs_file=@/tmp/f.mat \
   https://api.meltemi.fun/api/rehab/upload/data
 ```

 - 会话报告上传：/api/rehab/report/upload（multipart）
 ```bash
 printf "%s" "%PDF-1.4_domain" >/tmp/r.pdf
 curl -sS -F session_id=4 -F report_file=@/tmp/r.pdf \
   https://api.meltemi.fun/api/rehab/report/upload
 ```

 - 旧接口 - 注册用户：/api/user/register
 ```bash
 curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"name":"客户端用户A","age":26,"gender":"男"}' \
   https://api.meltemi.fun/api/user/register
 ```

 - 旧接口 - 报告保存：/api/report/save（multipart）
 ```bash
 printf "%s" "%PDF-1.4_legacy" >/tmp/legacy.pdf
 curl -sS -F user_id=47 -F report_file=@/tmp/legacy.pdf \
   https://api.meltemi.fun/api/report/save
 ```

 ## 备注
 - 127.0.0.1:5000 是“服务器本机回环地址”，在你的电脑上访问它不会指向云端；外网统一使用域名 https://api.meltemi.fun/ 访问。
 - 根路径“/”未定义返回 404，建议使用上表中的具体路由进行验证。
