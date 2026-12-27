#!/usr/bin/env bash
set -eo pipefail
umask 077
cd "$HOME"
test "$(hostname)" = ip-172-31-46-144 || { echo 'Unexpected instance'; exit 1; }
if test -s "$HOME/codyssey-response.log" && ! grep -qx "HTTP 401" "$HOME/codyssey-response.log"; then
    echo 'Existing result found. Skipping the request.'
    exit 0
fi
{
  echo '== EC2 BEFORE STOP =='
  date -u
  hostname
  cat /proc/sys/kernel/random/boot_id
  sha256sum /var/www/html/codyssey.html
  systemctl is-enabled nginx
  systemctl is-active nginx
  curl -fsSi http://127.0.0.1/codyssey.html
} | tee "$HOME/codyssey-before.log"
set -o pipefail
(
  set +x
  unset GEMINI_API_KEY
  while true; do
    read -rs -p 'Gemini 키 입력 후 Enter: ' GEMINI_API_KEY || exit 1
    echo
    if [[ "$GEMINI_API_KEY" =~ ^[A-Za-z0-9._-]{30,}$ ]]; then break; fi
    echo '복사한 값이 키 형식과 다릅니다. AI Studio에서 키를 다시 복사해 주세요.'
  done
  export GEMINI_API_KEY
  echo 'GEMINI_API_KEY 설정 완료'
  python3 - <<'PY'
import os, json, http.client
from pathlib import Path

key = os.environ.pop("GEMINI_API_KEY").strip()
if not key or not key.isascii() or not key.isprintable() or " " in key:
    raise SystemExit("키 형식을 확인하세요.")
host = "generativelanguage.googleapis.com"
path = "/v1beta/models/gemini-3.1-flash-lite:generateContent"
question = "클라우드 서버가 무엇인지 한국어 한 문장으로 설명해 줘."
body = json.dumps({"contents":[{"parts":[{"text":question}]}]}, ensure_ascii=False)
print("POST https://" + host + path)
print("Content-Type: application/json")
print("x-goog-api-key: [값 생략]")
print(body, flush=True)
conn = http.client.HTTPSConnection(host, timeout=30)
try:
    conn.request("POST", path, body.encode(), {"Content-Type":"application/json", "x-goog-api-key":key})
    res = conn.getresponse()
    print("HTTP", res.status)
    data = res.read().decode()
    print(data if key not in data else "키가 포함되어 출력을 차단했습니다.")
except Exception as e:
    print(type(e).__name__, str(e).replace(key, "[비공개]"))
finally:
    conn.close()
for name in (".bash_history", ".bashrc", ".profile", ".env"):
    f = Path.home() / name
    if f.is_file():
        print(name, "키 발견" if key.encode() in f.read_bytes() else "키 없음")
PY
  unset GEMINI_API_KEY
  if [ -z "$GEMINI_API_KEY" ]; then echo 'GEMINI_API_KEY 해제 완료'; fi
) | tee "$HOME/codyssey-response.log"
