"""실행 기록과 제출 파일을 오프라인에서 대조한다. Python 3 표준 라이브러리만 사용한다."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def read(name):
    return (ROOT / name).read_text(encoding="utf-8")


def check(ok, label):
    if not ok:
        raise SystemExit(f"[불일치] {label}")
    print(f"[확인] {label}")


def main():
    log = read("docs/run-log.md")
    page = read("web/codyssey.html").encode("utf-8")
    http = read("evidence/nginx-response.txt")
    headers, body = http.split("\n\n", 1)
    check(http in log and headers.startswith("HTTP/1.1 200 OK\n"), "Nginx 응답과 실행 기록")
    check(body.encode("utf-8") == page and f"Content-Length: {len(page)}" in headers.splitlines(),
          f"HTML 본문과 응답 크기 {len(page)}바이트")
    checksum = hashlib.sha256(page).hexdigest()
    check(f"{checksum}  /var/www/html/codyssey.html" in log, "중지 전 서버의 HTML 해시")
    check("```bash\n" + read("scripts/request.sh") + "```" in log, "EC2에서 실행한 스크립트")

    trace = log.split("x-goog-api-key: [값 생략]\n", 1)[1]
    request, answer = trace.split("\nHTTP 200\n", 1)
    check(json.loads(request) == json.loads(read("evidence/gemini-request.json")), "Gemini 질문")
    recorded, _ = json.JSONDecoder().raw_decode(answer)
    recorded.pop("responseId", None)
    recorded["candidates"][0]["content"]["parts"][0].pop("thoughtSignature", None)
    saved = json.loads(read("evidence/gemini-response.json"))
    check(recorded == saved, "Gemini 답변과 모델 정보")
    usage = saved["usageMetadata"]
    check(usage["promptTokenCount"] + usage["candidatesTokenCount"] == usage["totalTokenCount"] == 58,
          "Gemini 입력과 출력 합계 58토큰")


if __name__ == "__main__":
    main()
