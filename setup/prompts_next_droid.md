 # 下一会话可复用提示词

 更新时间：2025-10-14

 ## 启动校验型提示词
 - “请先阅读 setup/handover_next_droid.md、setup/accessible_endpoints_20251013.md 与 setup/M4_ops_20251014.md，并用 setup/scripts/cloud_5000_smoke_quick.sh 对 https://api.meltemi.fun 进行快速冒烟，贴出关键输出与结论。”

 ## 运维检查提示词
 - “检查 geerji-5000.service 是否 enabled/active，Nginx 配置 syntax 是否 OK，并验证 /api/rehab/stats 外网 200，给出命令与结果。”

 ## 客户端改造提示词（M5）
 - “在不影响既有小程序与旧接口的前提下，将客户端 API 基址切换为 https://api.meltemi.fun，保留5002回退；添加 X-Device-Id/X-Instance-Id/X-App-Type/X-Mode 头，并适配 /api/identity/resolve 与 /api/rehab/*，提交最小变更与测试样例。”

 ## 故障排查提示词
 - “当根路径返回404时，请改用具体路由（/api/rehab/stats 等）验证；若 curl 报 ‘Could not resolve host: application’，请检查 JSON 字符串引号与转义。”
