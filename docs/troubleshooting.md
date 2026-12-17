# 오류 및 조치 기록

## 1. IAM 사용자 로그인 중 인증 실패

AWS 콘솔에서 실습용 사용자로 로그인할 때 아래 메시지가 표시됐다.

```text
Authentication failed
인증 정보가 정확하지 않습니다. 다시 시도하십시오.
```

**원인 확인**　로그인 화면의 첫 칸은 ‘계정 ID 또는 별칭’이었다. 가입 이메일을 입력하는 루트 로그인과 혼동했을 가능성이 있다. 오류 문구만으로 어떤 항목이 틀렸는지 확정할 수는 없었다.

**조치**　IAM 로그인에는 12자리 AWS 계정 번호 또는 별칭, IAM 사용자 이름, 해당 사용자의 암호가 필요하다는 점을 확인했다. IAM 사용자로 다시 로그인했다.

**재확인**　로그인 후 CloudShell에서 아래 명령을 실행했다.

```text
~ $ aws sts get-caller-identity
{
    "UserId": "AIDA4ENB3MEE2YSAXUFD7",
    "Account": "834099962121",
    "Arn": "arn:aws:iam::834099962121:user/codyssey-lab"
}
```

**결과**　인증 실패가 해결됐다. 반환된 ARN 끝이 `user/codyssey-lab`이므로 실습용 사용자로 명령을 실행한 것을 확인했다.

## 2. EC2 목록 하단의 서비스 상태 조회

```text
서비스 상태
액세스 거부됨
```

**확인한 사실**　인스턴스 목록에는 실습 서버가 ‘실행 중’, 상태 검사가 ‘초기화’로 표시됐다. ‘액세스 거부됨’은 아래쪽 서비스 상태 카드에 표시됐다. 이 문구만으로 SSH 접속이나 인스턴스 상태 검사 실패를 판단할 수 없다.

**조치**　인스턴스 목록을 다시 확인하고 서울 CloudShell에서 실습 서버의 상태를 별도로 조회했다.

```text
~ $ aws ec2 describe-instance-status --instance-ids "$ID" --query 'InstanceStatuses[].{Instance:InstanceStatus.Status,System:SystemStatus.Status}' --output json
[
    {
        "Instance": "ok",
        "System": "ok"
    }
]
```

**결과**　인스턴스 목록에는 ‘3/3 검사 통과’가 표시됐다. 서비스 상태 카드에는 여전히 ‘액세스 거부됨’이 표시됐지만 실습 서버의 상태는 직접 확인할 수 있었다. 해당 카드의 조회 권한 문제는 미해결이다.

## 3. Ubuntu에서 Windows 명령을 실행한 오류

```text
ubuntu@ip-172-31-46-144:~$ & "$HOME\Documents\Codex\2026-12-17\new-chat-3\work\gemini.cmd"
-bash: syntax error near unexpected token `&'
```

**원인**　화면에 `ubuntu@`가 표시된 상태였다. 이때는 서버의 Bash가 명령을 해석한다. 맨 앞의 `&`로 프로그램을 시작하는 문법은 Windows PowerShell에서 사용한다. Gemini에 요청을 보내기 전에 명령 해석 단계에서 멈췄다.

**조치와 결과**　`exit`로 SSH 연결을 끊고 `PS`로 시작하는 Windows 창에서 같은 명령을 실행했다. 파일 전송이 진행되고 서버의 중지 전 점검이 시작됐다.

```text
ubuntu@ip-172-31-46-144:~$ exit
logout
Connection to 15.165.203.107 closed.
PS C:\Users\fiea60681950.GNIA> & "$HOME\Documents\Codex\2026-12-17\new-chat-3\work\gemini.cmd"
```

```text
== EC2 BEFORE STOP ==
Thu Dec 17 07:35:56 UTC 2026
ip-172-31-46-144
```

## 4. Gemini 인증 실패

```text
GEMINI_API_KEY 설정 완료
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent
Content-Type: application/json
x-goog-api-key: [값 생략]
{"contents": [{"parts": [{"text": "클라우드 서버가 무엇인지 한국어 한 문장으로 설명해 줘."}]}]}
HTTP 401
{
  "error": {
    "code": 401,
    "message": "API key not valid. Please pass a valid API key.",
    "status": "UNAUTHENTICATED",
    "details": [
      {
        "@type": "type.googleapis.com/google.rpc.ErrorInfo",
        "reason": "ACCESS_TOKEN_TYPE_UNSUPPORTED",
        "metadata": {
          "method": "google.ai.generativelanguage.v1beta.GenerativeService.GenerateContent",
          "service": "generativelanguage.googleapis.com"
        }
      }
    ]
  }
}

.bash_history 키 없음
.bashrc 키 없음
.profile 키 없음
GEMINI_API_KEY 해제 완료
```

**원인 확인**　서버가 응답했으므로 요청은 Google에 도달했다. `401`과 `UNAUTHENTICATED`는 전달한 인증 정보를 서비스가 받아들이지 않았다는 뜻이다. 어떤 문자열을 잘못 입력했는지는 보안을 위해 남기지 않았다.

**조치**　키 입력 안내가 나온 뒤 실습용 키를 다시 복사해 입력했다. 너무 짧거나 형식이 맞지 않는 입력은 전송 전에 다시 받도록 했다. 숨김 입력 중에는 화면에 별표도 표시되지 않는다.

```text
복사한 값이 키 형식과 다릅니다. AI Studio에서 키를 다시 복사해 주세요.

GEMINI_API_KEY 설정 완료
```

**재확인**　같은 모델과 질문으로 다시 요청해 아래 상태를 받았다. 전체 본문은 [실행 기록](run-log.md)에 보관했다.

```text
HTTP 200
```

## 5. 재시작 뒤 별도 작업 환경에서 SSH 연결 차단

재시작 전후의 페이지를 추가로 대조하려고 SSH를 시도했다. 새 공인 IP는 과제 규칙에 따라 체크리스트에만 적고 아래 오류에서는 주소 부분만 가렸다.

```text
ssh: connect to host [재시작 후 공인 IPv4] port 22: Permission denied
```

**조치와 결과**　AWS 콘솔에서 인스턴스가 실행 중이고 TCP 22의 출처가 기존 PC 공인 주소 한 개로 제한된 것을 재확인했다. 접속 범위를 넓히지 않았다. 연결이 거부된 구체적인 원인은 확정하지 못했다. 재시작한 서버의 디스크와 네트워크 정보는 AWS 콘솔에서 대조했다.

## 6. 개인 키 파일을 삭제할 때 ‘액세스가 거부되었습니다’가 나온 이유

AWS에서 키페어를 삭제한 뒤에도 Windows 다운로드 폴더에 개인 키 파일이 남아 있었다. 자동화 환경의 첫 삭제 시도에서 다음 오류가 나왔다.

```text
Remove-Item -LiteralPath $Key
Access to the path 'C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem' is denied.
```

PC의 Windows PowerShell에서 직접 실행한 명령과 오류 원문이다. 화면 너비에 따라 나뉜 줄은 이어 적었다.

```powershell
$Key = Join-Path $HOME 'Downloads\codyssey-lab-key.pem'
if (Test-Path -LiteralPath $Key) { Remove-Item -LiteralPath $Key -Force }
```

```text
Remove-Item : C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem 항목을 제거할 수 없습니다. 경로에 대한 액세스가 거부되었습니다.
위치 줄:1 문자:36
+ ... st-Path -LiteralPath $Key) { Remove-Item -LiteralPath $Key -Force }
+                                  ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    + CategoryInfo          : InvalidArgument: (C:\Users\fiea60...ey-lab-key.pem:FileInfo) [Remove-Item], ArgumentException
    + FullyQualifiedErrorId : RemoveFileSystemItemArgumentError,Microsoft.PowerShell.Commands.RemoveItemCommand
```

**원인**　접속 전 보안을 위해 상속을 끄고 파일을 본인만 읽을 수 있게 설정했다. 파일의 권한 목록에는 본인의 읽기 권한 `(R)`만 있었다. `-Force`를 붙여도 Windows의 접근 권한 제한은 우회할 수 없다.

```text
icacls.exe $Key
C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem GNIA\fiea60681950:(R)
```

**조치**　다운로드 폴더의 권한은 그대로 두고 이 파일 하나에만 본인의 삭제 권한 `D`를 추가했다. 이어서 파일을 지우고 같은 경로를 다시 검사했다.

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $Key = Join-Path $HOME 'Downloads\codyssey-lab-key.pem'
    if (Test-Path -LiteralPath $Key -PathType Leaf) {
        $Me = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
        icacls.exe $Key /grant "${Me}:D"
        if ($LASTEXITCODE -ne 0) { throw '삭제 권한 설정 실패' }
        Remove-Item -LiteralPath $Key
    }
    Test-Path -LiteralPath $Key
}
```

```text
처리된 파일: C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem
1 파일을 처리했으며 0 파일은 처리하지 못했습니다.
False
```

**결과**　처리 실패가 0개였고 `Test-Path`가 `False`를 반환했다. [체크리스트](cleanup-checklist.md)에서 같은 이름으로 받은 복사본도 0개임을 확인했다.

참고 자료 · [Microsoft의 icacls 권한 목록](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/icacls) · [PowerShell Remove-Item의 Force 옵션](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/remove-item#-force)
