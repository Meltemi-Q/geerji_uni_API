 # 云端“旧接口”冒烟（经域名）- 2025-10-13

 环境：api.meltemi.fun → Cloudflare → Nginx(80→5000) → Flask → MySQL 8.0

 ## 步骤与结果

 1) 注册用户 /api/user/register
 命令：
 ```bash
 BASE=http://api.meltemi.fun
 printf '{"name":"客户端用户A","age":26,"gender":"男"}' >/tmp/reg.json
 curl -sS -H "Content-Type: application/json" -X POST --data @/tmp/reg.json "$BASE/api/user/register"
 ```
 ```json
 {"success":true,"message":"用户信息已创建","data":{"user_id":47}}
 ```
 
 2) 查询用户信息 /api/user/info?user_id=47（返回包含该用户在内的列表片段）
 命令：
 ```bash
 curl -sS "$BASE/api/user/info?user_id=47"
 ```
 ```json
 {"success":true,"message":"获取用户信息成功","data":[{"id":47,"name":"客户端用户A","age":26,"gender":"男"}, ...]}
 ```
 
 3) 上传报告（旧接口）/api/report/save
 命令：
 ```bash
 printf "%s" "%PDF-1.4_legacy" >/tmp/legacy.pdf
 curl -sS -F user_id=47 -F report_file=@/tmp/legacy.pdf "$BASE/api/report/save"
 ```
 ```json
 {"success":true,"message":"报告保存成功","data":{"report_id":28,"file_path":"47/1760343269_legacy.pdf"}}
 ```
 
 4) 报告列表 /api/report/list?user_id=47
 命令：
 ```bash
 curl -sS "$BASE/api/report/list?user_id=47"
 ```
 ```json
 {"success":true,"message":"获取报告列表成功","data":[{"id":28,"name":"客户端用户A","report_path":"47/1760343269_legacy.pdf","created_at":"2025-10-13T16:14:29"}]}
 ```
 
 5) 最新报告 /api/report/latest?user_id=47
 命令：
 ```bash
 curl -sS "$BASE/api/report/latest?user_id=47"
 ```
 ```json
 {"success":true,"message":"获取最新报告成功","data":[{"user_id":47,"id":28,"name":"客户端用户A","report_path":"47/1760343269_legacy.pdf","created_at":"2025-10-13T16:14:29","age":26,"gender":"男"}]}
 ```
 
 6) 报告下载 /api/report/download?report_id=28
 命令：
 ```bash
 curl -sS -o /tmp/legacy_dl.pdf "$BASE/api/report/download?report_id=28" \
   && stat -c 'DOWNLOAD_OK size=%s' /tmp/legacy_dl.pdf
 ```
 - 保存到 /tmp/legacy_dl.pdf，校验：size=207 字节
 
 ## 结论
 - 旧接口（客户端/小程序使用的用户与报告链路）在统一入口下保持可用；与康复链路互不影响。
