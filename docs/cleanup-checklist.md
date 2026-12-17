# 클라우드 자원 점검 및 정리 체크리스트

**서울 · 2026년 12월 17일 · EC2 종료와 연결 자원 정리 확인**

생성 시각은 한국 시각(KST)이다. 시각을 따로 제공하지 않은 항목은 ‘해당 없음’으로 표기했다. [실행 기록](run-log.md)의 UTC 출력에 9시간을 더했다.

| 자원 | 식별자 | 생성 시각(KST) | 과금 시작 시점과 비용 | 정리 후 조회 결과 |
|---|---|---|---|---|
| EC2 | i-06d42a7760277bf92 | 16:09:56 | 실행 상태부터 시간에 비례, 중지 중 컴퓨팅 비용 없음 | 종료됨 |
| 키페어 | codyssey-lab-key · key-006a77415dd4e6455 | 16:05:12.149 | 등록 자체 무료 | 재조회 0개 |
| PC 개인 키 | `Downloads\codyssey-lab-key.pem` | 해당 없음 | 로컬 파일 · AWS 요금 없음 | 삭제 확인 · `False`, 같은 이름의 파일 0개 |
| EBS gp3 8GiB | vol-00d28343329324b79 | 16:09:56.949 | 용량 확보부터 삭제까지, 중지 중에도 발생 | 종료 시 삭제 · 리전 내 0개 |
| 보안 그룹 | sg-088a0f592e832e8b0 · launch-wizard-1 | 16:09:54 | 규칙 자체 무료 | 삭제 · 기본 그룹만 남음 |
| 공인 IPv4 | 54.180.113.123 | 해당 없음 | 할당부터 반환까지 시간당 0.005달러 | 종료 후 연결 해제 |
| 기본 네트워크 인터페이스 | eni-0990418465e7f7c8b | 해당 없음 | 기본 인터페이스 자체 별도 요금 없음 | 리전 내 0개 |
| IAM 실습 사용자 | arn:aws:iam::834099962121:user/codyssey-lab | 해당 없음 | 사용자 자체 무료 | 이력 조회에 사용 · 계정 유지 |
| Gemini 실습용 키 | codyssey-cloud-ai · codyssey-cloud-lab | 해당 없음 | 키 생성 자체 무료, 호출은 모델과 등급별 한도 적용 | 환경변수 해제 · 발급처에서 삭제 후 재조회 |

표의 공인 주소는 보너스 실습에서 다시 켠 뒤의 값이다. 최초 주소는 [실행 기록](run-log.md)에 남겼다. 자동 할당 주소라 별도로 보유한 탄력적 IP는 없다.

## 종료 및 삭제 후 다시 조회한 결과

EC2 콘솔에서 서울 리전을 유지하고 인스턴스, 볼륨, 키 페어, 보안 그룹, 네트워크 인터페이스 목록을 다시 열었다. 종료한 서버가 목록에 남았으므로 표시된 상태를 그대로 기록했다. 아래는 화면에서 확인한 문구다.

```text
codyssey-ai-lab
i-06d42a7760277bf92
종료됨

현재 이 리전에 볼륨이 없습니다.

1개의 키 페어 삭제 완료
표시할 키 페어 없음

보안 그룹(sg-088a0f592e832e8b0 | launch-wizard-1)이 삭제되었습니다.
보안 그룹 (1)
default

네트워크 인터페이스 없음
이 리전에는 네트워크 인터페이스가 없음
```

종료 후 해당 서버의 공인 주소 칸은 `–`였고 네트워크 인터페이스도 남아 있지 않았다. 기본 보안 그룹은 원래 있던 자원이라 유지했다. 실습용 Gemini 키는 AI Studio의 해당 프로젝트에서 삭제하고 새로 고침 후 이름이 목록에 없는 것을 확인했다.

### PC에서 개인 키 재조회

본인에게 해당 파일의 삭제 권한만 추가해 지웠다. [삭제 명령과 출력](troubleshooting.md)을 기록하고 2026년 12월 17일 17:03:43(KST)에 다운로드 폴더에서 원래 경로와 같은 이름의 복사본을 다시 조회했다.

```powershell
Test-Path -LiteralPath "$HOME\Downloads\codyssey-lab-key.pem"
(Get-ChildItem -LiteralPath "$HOME\Downloads" -Filter 'codyssey-lab-key*.pem' -File).Count
```

```text
False
0
```

## CloudTrail 이벤트

| 이벤트 | 시각(KST) | 실행한 사용자 | 인스턴스 ID | 이벤트 ID |
|---|---|---|---|---|
| RunInstances | 2026-12-17 16:09:56 | codyssey-lab | i-06d42a7760277bf92 | 3e887445-3db1-4671-be50-708fb0a11986 |
| TerminateInstances | 2026-12-17 16:53:03 | codyssey-lab | i-06d42a7760277bf92 | e624dc9a-eca9-46c8-80ce-f7d99c06f796 |

서울 이벤트 기록에서 확인한 생성 및 종료 행에서 옮긴 원문이다. 중지 요청인 `StopInstances`는 종료 요청과 구별해 [실행 기록](run-log.md)에 적었다.

```text
RunInstances
12월 17, 2026, 16:09:56 (UTC+09:00)
codyssey-lab
ec2.amazonaws.com
snap-057bfda6e8a5b8794, vpc-00ab24edcaf8577f1, ami-092b1329d209924aa, eni-0990418465e7f7c8b, i-06d42a7760277bf92, codyssey-lab-key, sg-088a0f592e832e8b0, launch-wizard-1, subnet-011827d91975f72b9

TerminateInstances
12월 17, 2026, 16:53:03 (UTC+09:00)
codyssey-lab
ec2.amazonaws.com
AWS::EC2::Instance
i-06d42a7760277bf92
```

## 비용 확인

CloudTrail 요청 시각으로 본 두 실행 구간은 32분 45초와 1분 49초다. 합계 약 34분 34초이며 실제 과금 초와는 차이가 있을 수 있다. 중지 중에도 디스크는 남아 있었다. 한 시간 기준으로 컴퓨터 약 0.013달러, 공인 주소 0.005달러, 기본 성능 디스크 약 0.001~0.002달러로 잡으면 약 0.02달러다. 기본 성능을 넘는 추가 용량이나 처리량은 설정하지 않았다. 무료 플랜 크레딧, 세금과 전송량 적용 전 추정치이며 실제 청구액은 미확인이다.

2026-12-17 기준 참고 자료 · [EC2](https://aws.amazon.com/ec2/pricing/on-demand/) · [중지와 시작](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Stop_Start.html) · [EBS](https://aws.amazon.com/ebs/pricing/) · [IPv4와 VPC](https://aws.amazon.com/vpc/pricing/) · [IAM](https://aws.amazon.com/iam/) · [Gemini](https://ai.google.dev/gemini-api/docs/pricing)
