# 云端全量冒烟（经域名/Cloudflare/Nginx）- 2025-10-13

环境：api.meltemi.fun → Cloudflare → Nginx(80→proxy 127.0.0.1:5000) → Gunicorn@5000 → Flask → MySQL 8.0(nir_system)

## 步骤与结果

1) 身份解析 /api/identity/resolve
```json
{"success":true,"message":"解析成功","data":{"user_id":46}}
```

2) 会话开始 /api/rehab/session/start
```json
{"success":true,"message":"会话已开始","data":{"session_id":4,"session_uuid":"S_1760343225182"}}
```

3) 运动上传（兼容入口 /api/upload/data）
```json
{"success":true,"message":"上传成功","data":{"session_id":4,"record_id":2,"data_type":"motion","manufacturer":"kanglian","file_path":"rehab_data/2025-10-13/motion_kanglian_1760343225_m.mat","file_size_mb":0.0}}
```

4) fNIRS上传（/api/rehab/upload/data）
```json
{"success":true,"message":"上传成功","data":{"session_id":4,"record_id":2,"data_type":"fnirs","manufacturer":"golgi","file_path":"rehab_data/2025-10-13/fnirs_golgi_1760343226_f.mat","file_size_mb":0.0}}
```

5) 会话报告上传（/api/rehab/report/upload）
```json
{"success":true,"message":"会话报告上传成功","data":{"session_id":4,"report_id":27,"file_path":"45/1760343227_r.pdf"}}
```

6) 会话结束（/api/rehab/session/finish）
```json
{"success":true,"message":"会话已结束","data":null}
```

7) 统计（/api/rehab/stats）
```json
{"success":true,"message":"统计成功","data":{"sessions":4,"fnirs_records":2,"motion_records":2}}
```

## 结论
- 经域名端到端链路（Cloudflare→Nginx→Gunicorn→Flask→MySQL）验证通过；数据入库与文件落盘正常。
- Nginx 已新增 80 端口 server 块反代到 5000，Cloudflare 默认 HTTP 访问不受影响。
