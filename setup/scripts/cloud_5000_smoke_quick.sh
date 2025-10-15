 #!/usr/bin/env bash
 set -euo pipefail
 BASE="https://api.meltemi.fun"
 ts() { date +%H:%M:%S; }
 echo "[$(ts)] GET stats" && curl -sS "$BASE/api/rehab/stats" | tee /tmp/q_stats.json
 echo "[$(ts)] POST identity.resolve" && curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"id_type":"external_patient_id_5002","id_value":"P_QUICK_'$(date +%s)'","create_if_missing":true,"name":"快速冒烟","age":30,"gender":"男"}' \
   "$BASE/api/identity/resolve" | tee /tmp/q_iden.json
 UID=$(sed -nE 's/.*"user_id":([0-9]+).*/\1/p' /tmp/q_iden.json | head -n1)
 echo "[$(ts)] POST session.start (user_id=$UID)" && curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"user_id":'"$UID"',"manufacturer":"golgi"}' \
   "$BASE/api/rehab/session/start" | tee /tmp/q_start.json
 SID=$(sed -nE 's/.*"session_id":([0-9]+).*/\1/p' /tmp/q_start.json | head -n1)
 echo "[$(ts)] POST session.finish (session_id=$SID)" && curl -sS -H "Content-Type: application/json" \
   -X POST --data '{"session_id":'"$SID"'}' \
   "$BASE/api/rehab/session/finish" | tee /tmp/q_finish.json
 echo "[$(ts)] GET stats" && curl -sS "$BASE/api/rehab/stats" | tee /tmp/q_stats2.json
 echo "Done."
