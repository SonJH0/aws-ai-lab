# 클라우드 인스턴스 및 AI API 실행 기록

> 2026년 12월 17일 · 서울 리전. 명령과 출력은 실습 화면에서 옮겼다. 한국 시각(KST)은 UTC보다 9시간 빠르다.

## 1. 시작 전 확인

| 항목 | 확인 내용 |
|---|---|
| AWS 가입과 루트 MFA | 완료 · 본인 확인 |
| 계정 플랜 | 무료 플랜 · 본인 확인. 유료 플랜용 예산 알림 의무는 해당 없음 |
| 리전 | 아시아 태평양(서울) ap-northeast-2 선택 · 본인 확인 |
| 예상 시간과 비용 | 계획 단계 추정치 · 서울에서 1시간 사용 시 Linux t3.micro 약 0.013달러 + gp3 8 GiB 약 0.001~0.002달러 + 공인 IPv4 1개 0.005달러 ≈ 0.02달러. 세금·크레딧·전송 요금 제외. 시작 전 CPU 크레딧 사양을 표준으로 선택했다. |
| AI 서비스와 모델 | Google AI Studio의 실습 전용 프로젝트 `codyssey-cloud-lab`에서 Gemini API 키를 발급했다. 실습 프로젝트의 무료 등급을 확인했다. 응답 기준 모델과 사용량은 5절에 기록했다. |
| 데이터 정책 | [Gemini API 이용 약관](https://ai.google.dev/gemini-api/terms) · 무료 서비스에서 입력과 응답이 제품 개선에 사용되거나 사람이 검토할 수 있어 공개 가능한 예제 질문만 전송했다. |

## 2. IAM으로 로그인한 근거

실습용 IAM 사용자 `codyssey-lab`으로 AWS 콘솔에 접속했다. CloudShell 탭에 서울 리전 `ap-northeast-2`가 표시됐다.

| 생성 전 검토 화면의 정책 | 용도 |
|---|---|
| AmazonEC2FullAccess | EC2 서버와 관련 자원 관리 |
| AWSCloudShellFullAccess | 브라우저에서 AWS 명령 실행 |
| AWSCloudTrail_ReadOnlyAccess | 서버 생성과 종료 등 작업 이력 조회 |
| IAMUserChangePassword | 첫 로그인 시 본인 암호 변경 |

```text
~ $ aws sts get-caller-identity
{
    "UserId": "AIDA4ENB3MEE2YSAXUFD7",
    "Account": "834099962121",
    "Arn": "arn:aws:iam::834099962121:user/codyssey-lab"
}
```

`Account` 값과 `Arn` 안의 12자리 계정 번호가 일치한다. `Arn` 끝의 `user/codyssey-lab`으로 실제 명령을 실행한 사용자를 확인했다.

```text
~ $ echo $AWS_REGION
ap-northeast-2
```

CloudShell이 기본으로 사용하는 리전은 서울(`ap-northeast-2`)이다. 위 명령은 리전 설정을 바꾸지 않고 현재 값을 화면에 표시한다.

## 3. 생성 및 접속 전 점검

생성 전 설정 화면에서 확인한 값은 다음과 같다. 실제 실행 환경은 4.2절에서 확인했다.

```text
codyssey-ai-lab
Ubuntu Server 26.04 LTS (HVM), SSD Volume Type
t3.micro
온디맨드 Linux 기본 요금: 0.013 USD 시간당
크레딧 사양
표준
볼륨 1 (AMI 루트)(사용자 지정)
디바이스 이름 - 필수
/dev/sda1
크기(GiB)
8
볼륨 유형
gp3
IOPS
3000
처리량
125
종료 시 삭제
예
```

Ubuntu LTS는 장기간 보안 업데이트가 제공되는 버전이다. 이 이미지에는 실습에 필요한 Python 3.10 이상의 버전이 이미 설치돼 있었다.

키페어 이름은 `codyssey-lab-key`이고 Windows에서 확인한 개인 키 보관 위치는 `C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem`이다. 개인 키 내용은 기록하지 않았다.

네트워크 설정에서 퍼블릭 IP 자동 할당을 활성화하고 새 보안 그룹 이름이 `launch-wizard-1`로 표시된 것을 확인했다. SSH 허용 출처를 ‘위치 무관’에서 ‘내 IP’로 변경했다. HTTP와 HTTPS 외부 접속은 선택하지 않았다. 메타데이터 버전은 ‘V2만 해당(토큰 필수)’이다. 실제 적용된 규칙과 자원 ID는 생성 후 SSH 접속 전에 다시 조회했다.

EC2 콘솔에서 확인한 시작 결과

```text
성공
인스턴스를 시작했습니다. (i-06d42a7760277bf92)
```

인스턴스 목록을 처음 조회했을 때의 화면 문구

```text
인스턴스 (1)
Name             인스턴스 ID          인스턴스 상태   인스턴스 유형   상태 검사   가용 영역
codyssey-ai-lab  i-06d42a7760277bf92  실행 중         t3.micro        초기화      ap-northeast-2c
```

다시 조회한 인스턴스 목록

```text
Name             인스턴스 ID          인스턴스 상태   인스턴스 유형   상태 검사       가용 영역
codyssey-ai-lab  i-06d42a7760277bf92  실행 중         t3.micro        3/3 검사 통과   ap-northeast-2c
```

### 3.1. 인스턴스와 네트워크

서울 CloudShell에서 아래 명령을 실행했다. 시각 뒤의 `+00:00`은 UTC를 뜻한다. 한국 시각은 이 값에 9시간을 더한다.

```text
~ $ export AWS_REGION=ap-northeast-2
~ $ export AWS_PAGER=""
~ $ ID="i-06d42a7760277bf92"
~ $ aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].{InstanceID:InstanceId,State:State.Name,Type:InstanceType,LaunchTime:LaunchTime,PublicIP:PublicIpAddress,PrivateIP:PrivateIpAddress,KeyName:KeyName,SecurityGroups:SecurityGroups,Volumes:BlockDeviceMappings[].Ebs,Network:NetworkInterfaces[].NetworkInterfaceId}' --output json
{
    "InstanceID": "i-06d42a7760277bf92",
    "State": "running",
    "Type": "t3.micro",
    "LaunchTime": "2026-12-17T07:09:56+00:00",
    "PublicIP": "15.165.203.107",
    "PrivateIP": "172.31.46.144",
    "KeyName": "codyssey-lab-key",
    "SecurityGroups": [
        {
            "GroupId": "sg-088a0f592e832e8b0",
            "GroupName": "launch-wizard-1"
        }
    ],
    "Volumes": [
        {
            "AttachTime": "2026-12-17T07:09:56+00:00",
            "DeleteOnTermination": true,
            "Status": "attached",
            "VolumeId": "vol-00d28343329324b79",
            "EbsCardIndex": 0,
            "TrimState": "disabled"
        }
    ],
    "Network": [
        "eni-0990418465e7f7c8b"
    ]
}
```

최초 실행 시각은 한국 시각으로 2026년 12월 17일 16시 09분 56초다. 집이나 학교의 PC에서 SSH로 접속할 때는 서버의 공인 주소를 사용한다. 사설 주소는 AWS 내부 네트워크에서 사용한다. `DeleteOnTermination`이 `true`라서 종료 시 루트 디스크가 삭제되도록 설정됐다. 실제 삭제 여부는 종료 후 다시 조회했다.

### 3.2. 키페어와 루트 디스크

```text
~ $ aws ec2 describe-key-pairs --key-names codyssey-lab-key --query 'KeyPairs[].{Name:KeyName,ID:KeyPairId,Created:CreateTime}' --output json
[
    {
        "Name": "codyssey-lab-key",
        "ID": "key-006a77415dd4e6455",
        "Created": "2026-12-17T07:05:12.149000+00:00"
    }
]
~ $ aws ec2 describe-volumes --filters "Name=attachment.instance-id,Values=$ID" --query 'Volumes[].{ID:VolumeId,Size:Size,Type:VolumeType,Created:CreateTime,State:State}' --output json
[
    {
        "ID": "vol-00d28343329324b79",
        "Size": 8,
        "Type": "gp3",
        "Created": "2026-12-17T07:09:56.949000+00:00",
        "State": "in-use"
    }
]
```

### 3.3. SSH 접속 전 보안 그룹 확인

```text
~ $ SG=$(aws ec2 describe-instances --instance-ids "$ID" --query 'Reservations[0].Instances[0].SecurityGroups[0].GroupId' --output text)
~ $ aws ec2 describe-security-groups --group-ids "$SG" --query 'SecurityGroups[].{ID:GroupId,Name:GroupName,Inbound:IpPermissions}' --output json
[
    {
        "ID": "sg-088a0f592e832e8b0",
        "Name": "launch-wizard-1",
        "Inbound": [
            {
                "IpProtocol": "tcp",
                "FromPort": 22,
                "ToPort": 22,
                "UserIdGroupPairs": [],
                "IpRanges": [
                    {
                        "CidrIp": "210.94.152.210/32"
                    }
                ],
                "Ipv6Ranges": [],
                "PrefixListIds": []
            }
        ]
    }
]
```

시작 포트와 끝 포트가 모두 22다. 이 보안 그룹은 지정된 공인 IPv4 한 개에서 들어오는 SSH 연결만 허용한다. 이 주소는 접속을 허용한 쪽의 주소다. SSH 명령의 목적지에는 EC2에 할당된 공인 IPv4를 사용한다.

### 3.4. CPU 크레딧과 상태 검사

```text
~ $ aws ec2 describe-instance-credit-specifications --instance-ids "$ID" --output json
{
    "InstanceCreditSpecifications": [
        {
            "InstanceId": "i-06d42a7760277bf92",
            "CpuCredits": "standard"
        }
    ]
}
~ $ aws ec2 describe-instance-status --instance-ids "$ID" --query 'InstanceStatuses[].{Instance:InstanceStatus.Status,System:SystemStatus.Status}' --output json
[
    {
        "Instance": "ok",
        "System": "ok"
    }
]
```

콘솔에서 3개 검사 모두 통과한 것을 확인했다. 명령에서는 그중 인스턴스와 시스템 상태를 골라 조회했고 둘 다 `ok`였다. CPU 크레딧은 설정한 대로 `standard`가 적용됐다.

### 3.5. Windows 개인 키와 접속 주소 확인

Windows PowerShell 5.1에서 실행한 명령

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $Key = Join-Path $HOME 'Downloads\codyssey-lab-key.pem'
    if (-not (Test-Path -LiteralPath $Key -PathType Leaf)) { throw '키 파일 경로를 확인해 주세요.' }
    $Me = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
    icacls.exe $Key /grant:r "$($Me):(R)"
    if ($LASTEXITCODE -ne 0) { throw '읽기 권한 설정 실패' }
    icacls.exe $Key /inheritance:r
    if ($LASTEXITCODE -ne 0) { throw '권한 상속 해제 실패' }
    icacls.exe $Key
    $Rules = @((Get-Acl -LiteralPath $Key).Access)
    if ($Rules.Count -ne 1 -or $Rules[0].IdentityReference.Value -ne $Me) { throw '키 권한을 다시 확인해 주세요.' }
    $MyIP = curl.exe -4 -fsS --max-time 10 https://checkip.amazonaws.com
    Write-Output "PC 공인 IP = $MyIP"
    if ($MyIP -ne '210.94.152.210') { throw 'PC 공인 IP와 SSH 허용 주소가 달라요.' }
    ssh.exe -o IdentitiesOnly=yes -i $Key ubuntu@15.165.203.107
}
```

```text
처리된 파일: C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem
1 파일을 처리했으며 0 파일은 처리하지 못했습니다.
처리된 파일: C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem
1 파일을 처리했으며 0 파일은 처리하지 못했습니다.
C:\Users\fiea60681950.GNIA\Downloads\codyssey-lab-key.pem GNIA\fiea60681950:(R)

1 파일을 처리했으며 0 파일은 처리하지 못했습니다.
PC 공인 IP = 210.94.152.210
The authenticity of host '15.165.203.107 (15.165.203.107)' can't be established.
ED25519 key fingerprint is SHA256:P6hjg4gQIEFxz2DCH458M+F+wRhBSvgGKDu85cyxD8o.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

`(R)`은 읽기 권한이다. 개인 키 권한 목록에는 현재 Windows 사용자만 표시됐다. PC 공인 IPv4는 SSH 22번 포트에 허용한 주소와 일치했다. SSH가 서버의 ED25519 지문을 보여 주고 확인을 요청했다. 이 시점까지는 로그인 성공 여부를 알 수 없다.

### 3.6. 접속할 서버의 신원 확인

서울 CloudShell에서 인스턴스 ID를 지정해 첫 부팅 때 기록된 서버의 ED25519 지문을 조회했다.

```text
~ $ aws ec2 get-console-output \
>   --region ap-northeast-2 \
>   --instance-id i-06d42a7760277bf92 \
>   --latest \
>   --query Output \
>   --output text | grep -i 'ED25519' | grep 'SHA256'
<14>Dec 17 07:10:17 cloud-init: 256 SHA256:P6hjg4gQIEFxz2DCH458M+F+wRhBSvgGKDu85cyxD8o root@ip-172-31-46-144 (ED25519)
```

AWS 시스템 로그와 PowerShell에서 표시된 ED25519 지문의 SHA256 값이 일치했다. 서버 지문은 접속하려는 서버가 맞는지 확인하는 데 쓰인다. PC에 보관한 개인 키는 접속자에게 로그인 권한이 있는지 증명하는 데 쓰인다.

## 4. SSH 접속과 내부 웹 서버

### 4.1. Windows PowerShell에서 SSH 로그인

로그인 명령과 접속 직후 표시된 첫 줄을 옮겼다.

```text
PS C:\Users\fiea60681950.GNIA> ssh.exe -i "$HOME\Downloads\codyssey-lab-key.pem" ubuntu@15.165.203.107
Welcome to Ubuntu 26.04.1 LTS (GNU/Linux 7.0.0-1021-aws x86_64)
```

### 4.2. Ubuntu 안에서 사용자와 서버 확인

```text
ubuntu@ip-172-31-46-144:~$ echo "===== 현재 접속 사용자 ====="
whoami

echo "===== 서버 이름 ====="
hostname

echo "===== 운영체제 ====="
cat /etc/os-release

echo "===== Python 버전 ====="
python3 --version

echo "===== 인스턴스 ID ====="
TOKEN=$(curl -fsS -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
curl -fsS -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id
echo
unset TOKEN
===== 현재 접속 사용자 =====
ubuntu
===== 서버 이름 =====
ip-172-31-46-144
===== 운영체제 =====
PRETTY_NAME="Ubuntu 26.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04.1 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=resolute
LOGO=ubuntu-logo
===== Python 버전 =====
Python 3.14.4
===== 인스턴스 ID =====
i-06d42a7760277bf92
ubuntu@ip-172-31-46-144:~$
```

서버 안에서 확인한 ID가 3.1절의 CloudShell 조회 결과와 일치했다. 운영체제는 Ubuntu 26.04.1 LTS이며 설치된 Python 3.14.4가 과제의 최소 버전인 3.10을 충족한다.

### 4.3. Nginx 설치와 내부 응답 확인

```text
ubuntu@ip-172-31-46-144:~$ sudo apt-get update -qq &&
sudo apt-get install -y nginx &&
printf '%s\n' '<!doctype html><html lang="ko"><meta charset="utf-8"><title>EC2 실습</title><h1>나의 첫 클라우드 서버</h1></html>' | sudo tee /var/www/html/codyssey.html >/dev/null &&
sudo nginx -t &&
sudo systemctl enable --now nginx &&
systemctl is-active nginx &&
curl -sS -i http://127.0.0.1/codyssey.html
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
Solving dependencies... Done
The following additional packages will be installed:
  nginx-common
Suggested packages:
  fcgiwrap nginx-doc ssl-cert
The following NEW packages will be installed:
  nginx nginx-common
0 upgraded, 2 newly installed, 0 to remove and 31 not upgraded.
Need to get 670 kB of archives.
After this operation, 1884 kB of additional disk space will be used.
Get:1 http://security.ubuntu.com/ubuntu resolute-security/main amd64v3 nginx-common all 1.28.3-2ubuntu1.16 [39.4 kB]
Get:2 http://security.ubuntu.com/ubuntu resolute-security/main amd64v3 nginx amd64 1.28.3-2ubuntu1.16 [631 kB]
Fetched 670 kB in 4s (165 kB/s)
Preconfiguring packages ...
Selecting previously unselected package nginx-common.
(Reading database ... 85350 files and directories currently installed.)
Preparing to unpack .../nginx-common_1.28.3-2ubuntu1.16_all.deb ...
Unpacking nginx-common (1.28.3-2ubuntu1.16) ...
Selecting previously unselected package nginx.
Preparing to unpack .../nginx_1.28.3-2ubuntu1.16_amd64v3.deb ...
Unpacking nginx (1.28.3-2ubuntu1.16) ...
Setting up nginx-common (1.28.3-2ubuntu1.16) ...
Created symlink '/etc/systemd/system/multi-user.target.wants/nginx.service' → '/usr/lib/systemd/system/nginx.service'.
Setting up nginx (1.28.3-2ubuntu1.16) ...
 * Upgrading binary nginx                                         [ OK ]
Processing triggers for man-db (2.13.1-1build1) ...
Processing triggers for ufw (0.36.2-9build1) ...
Scanning processes...
Scanning linux images...

Running kernel seems to be up-to-date.

No services need to be restarted.

No containers need to be restarted.

No user sessions are running outdated binaries.

No VM guests are running outdated hypervisor (qemu) binaries on this host.
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
Synchronizing state of nginx.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable nginx
active
HTTP/1.1 200 OK
Server: nginx/1.28.3 (Ubuntu)
Date: Thu, 17 Dec 2026 07:25:50 GMT
Content-Type: text/html
Content-Length: 125
Last-Modified: Thu, 17 Dec 2026 07:25:49 GMT
Connection: keep-alive
ETag: "6b238e7d-7d"
Accept-Ranges: bytes

<!doctype html><html lang="ko"><meta charset="utf-8"><title>EC2 실습</title><h1>나의 첫 클라우드 서버</h1></html>
```

`200 OK`는 웹 서버가 요청을 정상 처리했다는 뜻이다. 기본 환영 페이지도 같은 상태 코드를 줄 수 있어 응답 본문에서 직접 작성한 ‘나의 첫 클라우드 서버’까지 확인했다.

## 5. Gemini 요청과 키 관리

Windows PowerShell에서 실행한 명령이다. 스크립트는 기존 개인 키로 접속해 EC2 Ubuntu 안에서 Python 3 표준 라이브러리만으로 요청을 보냈다. 첫 인증 실패는 [오류 기록](troubleshooting.md)에 분리했다. 아래는 성공한 요청 한 건이다.

```powershell
& "$HOME\Documents\Codex\2026-12-17\new-chat-3\work\gemini.cmd"
```

```bat
@echo off
setlocal
cd /d "%~dp0"
set "PEM=%USERPROFILE%\Downloads\codyssey-lab-key.pem"
set "SERVER=ubuntu@15.165.203.107"
set "OPT=-o StrictHostKeyChecking=yes -o BatchMode=yes -o IdentitiesOnly=yes -o ConnectTimeout=12"
if not exist "%PEM%" goto error
scp.exe %OPT% -i "%PEM%" "..\aws-ai-lab\scripts\request.sh" "%SERVER%:codyssey-request.sh"
if errorlevel 1 goto error
ssh.exe %OPT% -tt -i "%PEM%" "%SERVER%" "bash codyssey-request.sh"
if errorlevel 1 goto error
scp.exe %OPT% -i "%PEM%" "%SERVER%:codyssey-before.log" "%SERVER%:codyssey-response.log" .
if errorlevel 1 goto error
echo DONE
exit /b 0
:error
echo STOP - Check the message above. Do not share your API key.
exit /b 1
```

### 서버에서 실행한 코드

`read -rs`로 키를 화면에 표시하지 않고 입력했다. `export`한 값은 현재 하위 셸과 그 안에서 시작한 프로그램의 환경에 잠시 존재한다. Python은 환경에서 값을 꺼내 HTTPS 헤더에만 넣는다. 키를 명령줄에 직접 쓰면 셸 기록에, 소스나 .env에 쓰면 디스크와 Git 기록에 남을 수 있다. 이 실습처럼 한 번만 호출할 때는 파일로 보관할 필요가 없다. 실행 중에는 같은 권한의 프로세스나 관리자가 값을 읽을 위험이 있어 작업 직후 `unset`으로 해제했다.

```bash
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
```

### 요청, 응답 본문과 키 검사 출력

```text
복사한 값이 키 형식과 다릅니다. AI Studio에서 키를 다시 복사해 주세요.

GEMINI_API_KEY 설정 완료
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:generateContent
Content-Type: application/json
x-goog-api-key: [값 생략]
{"contents": [{"parts": [{"text": "클라우드 서버가 무엇인지 한국어 한 문장으로 설명해 줘."}]}]}
HTTP 200
{
  "candidates": [
    {
      "content": {
        "parts": [
          {
            "text": "클라우드 서버는 물리적인 서버를 직접 소유하지 않고, 인터넷을 통해 가상화된 컴퓨팅 자원을 필요할 때마다 원격으로 빌려 쓰는 서비스를 말합니다.",
            "thoughtSignature": "ErcBCrQBAVjVB3uyFm9RNOVsuT7EeEUDf0nsfgQnva8icoWVdNorS1QW20kq/QJSDeKzPlIVoF7PDapChMN/TH+MVqfY9YBm0jlBMYHELTVhUxY93mccBJ9hd1CwC87f/m/Z3weohEJCMlVr+2SBVTUr2+SKRHLBXPLBMYxUTFyI2uLc/6IHGwFY9Np3n10n5xuCF+oNT5polm8izxP4VAJCNi/KIFYKScJmatwHcZb5j/DnuY3C/RFH"
          }
        ],
        "role": "model"
      },
      "finishReason": "STOP",
      "index": 0
    }
  ],
  "usageMetadata": {
    "promptTokenCount": 18,
    "candidatesTokenCount": 40,
    "totalTokenCount": 58,
    "promptTokensDetails": [
      {
        "modality": "TEXT",
        "tokenCount": 18
      }
    ],
    "serviceTier": "standard"
  },
  "modelVersion": "gemini-3.1-flash-lite",
  "responseId": "jJEja4AB1tn20w_85sXIDg"
}

.bash_history 키 없음
.bashrc 키 없음
.profile 키 없음
GEMINI_API_KEY 해제 완료
```

처음에 키 형식 검사가 한 번 입력을 거절했다. 이때는 서버에서 API 요청을 보내지 않았다. 다시 입력한 뒤 `HTTP 200`과 한국어 답변을 받았다. `modelVersion`은 `gemini-3.1-flash-lite`였다. 토큰은 모델이 글을 처리할 때 쓰는 단위다. 입력 18개에 답변 40개를 더한 58개가 `totalTokenCount`와 일치한다.

검사한 `.bash_history`, `.bashrc`, `.profile`에는 입력값이 없었다. `.env`는 파일이 있을 때만 검사하며 출력에 나타나지 않았다. 이 검사는 Ubuntu 홈의 지정한 파일에 한정된다. 변수 해제와 발급처에서의 키 폐기는 별개다.

## 6. 같은 서버를 중지했다가 다시 시작하기

중지 전 상태를 위 스크립트로 확인했다. `boot_id`는 부팅마다 달라지고, `sha256sum`은 파일 내용이 같은지 대조하는 데 사용한다.

```text
== EC2 BEFORE STOP ==
Thu Dec 17 07:37:24 UTC 2026
ip-172-31-46-144
08368d64-8ad8-4439-881c-4274ee013a48
2afabc12605f917dadb28c1134e13113560ea33200a580f1597ea143a442238b  /var/www/html/codyssey.html
enabled
active
HTTP/1.1 200 OK
Server: nginx/1.28.3 (Ubuntu)
Date: Thu, 17 Dec 2026 07:37:24 GMT
Content-Type: text/html
Content-Length: 125
Last-Modified: Thu, 17 Dec 2026 07:25:49 GMT
Connection: keep-alive
ETag: "6b238e7d-7d"
Accept-Ranges: bytes

<!doctype html><html lang="ko"><meta charset="utf-8"><title>EC2 실습</title><h1>나의 첫 클라우드 서버</h1></html>
```

### 중지 후 확인

EC2 콘솔에서 위 인스턴스 한 대를 선택하고 ‘인스턴스 중지’를 실행했다. OS 종료 건너뛰기는 선택하지 않았다. CloudTrail 이벤트 기록에서 확인한 내용이다.

```text
StopInstances
12월 17, 2026, 16:42:41 (UTC+09:00)
codyssey-lab
ec2.amazonaws.com
AWS::EC2::Instance
i-06d42a7760277bf92
```

EC2의 인스턴스 목록과 세부 정보, 스토리지, 보안 탭에서 확인한 값이다.

```text
codyssey-ai-lab
i-06d42a7760277bf92
중지됨
프라이빗 IPv4 주소
172.31.46.144
codyssey-lab-key
vol-00d28343329324b79
/dev/sda1
8
사용 중
연결됨
sg-088a0f592e832e8b0 (launch-wizard-1)
210.94.152.210/32
```


### 재시작과 비교 결과

서울 EC2 콘솔에서 중지된 `codyssey-ai-lab`을 선택한 뒤 ‘인스턴스 상태’에서 ‘인스턴스 시작’을 실행했다. CloudTrail에서 해당 인스턴스의 시작 이벤트를 조회했다.

```text
StartInstances
12월 17, 2026, 16:51:14 (UTC+09:00)
codyssey-lab
ec2.amazonaws.com
AWS::EC2::Instance
i-06d42a7760277bf92
```

EC2 세부 정보, 네트워킹, 스토리지와 보안 탭에서 재시작 후 확인한 값이다. 바뀐 공인 주소의 숫자는 [정리 체크리스트](cleanup-checklist.md)에만 적었다.

```text
codyssey-ai-lab
i-06d42a7760277bf92
실행 중
t3.micro
ap-northeast-2c
172.31.46.144
codyssey-lab-key
eni-0990418465e7f7c8b
vol-00d28343329324b79
/dev/sda1
8
사용 중
연결됨
sg-088a0f592e832e8b0 (launch-wizard-1)
22
TCP
210.94.152.210/32
```

| 확인 대상 | 중지 전 | 중지 후 | 다시 시작한 뒤 | 판단 |
|---|---|---|---|---|
| 서버 | i-06d42a7760277bf92 · 실행 중 | 같은 ID · 중지됨 | 같은 ID · 실행 중 | 같은 서버가 다시 켜졌다. |
| 사설 IPv4 | 172.31.46.144 | 172.31.46.144 | 172.31.46.144 | 내부 주소가 유지됐다. |
| 자동 할당 공인 IPv4 | 15.165.203.107 | 할당 해제 | 새 주소 할당 | 이전 주소는 사라졌다. 다음 SSH 접속 전에 주소를 다시 찾아야 한다. |
| 네트워크 인터페이스 | eni-0990418465e7f7c8b | 별도 조회 안 함 | 같은 ID | 서버의 가상 네트워크 장치는 유지됐다. |
| EBS | vol-00d28343329324b79 | 연결됨 | 같은 ID · 8GiB · 연결됨 | 저장 장치가 유지됐다. |
| SSH 보안 그룹 | sg-088a0f592e832e8b0 | 같은 그룹과 /32 규칙 | 같은 그룹 · TCP 22 · 같은 /32 | 접속 허용 범위가 유지됐다. |
| 키페어 | codyssey-lab-key | 같은 이름 | 같은 이름 | 서버에 등록된 키 이름이 유지됐다. |

**오래 켜 두기 전**에는 지금도 서버가 계속 응답해야 하는지 먼저 확인한다. 이 실습처럼 내부 확인만 끝나면 켜 둘 이유가 없다. 계속 필요할 때는 무료 크레딧의 잔액·만료일, 예산 알림, CPU 모드, 공인 주소와 디스크 요금, SSH 허용 범위를 확인한다. 중지하더라도 디스크 요금은 계속 계산된다.

**검증 범위**　중지 전 Nginx 응답과 페이지 해시는 위에 기록했다. 재시작 후에는 관리 콘솔에서 자원 식별자와 상태를 비교했다. 별도 작업 환경에서 SSH 연결을 시도했지만 차단되어 재시작 후의 파일 내용, 부팅 ID와 HTTP 응답은 확인하지 못했다.

## 7. 종료와 증거 보관

재시작 결과를 기록한 뒤 같은 인스턴스의 ‘종료(삭제)’를 선택했다. 종료와 자동 삭제, 키 정리 및 CloudTrail 재조회 결과는 [정리 체크리스트](cleanup-checklist.md)에 모았다.
