# 클라우드 자원 점검 및 정리 체크리스트

**서울 · 2026년 12월 17일 · 중지 확인, 최종 종료 전**

생성 시각은 한국 시각(KST)이다. 시각을 따로 제공하지 않은 항목은 ‘해당 없음’으로 표기했다. [실행 기록](run-log.md)의 UTC 출력에 9시간을 더했다.

| 자원 | 식별자 | 생성 시각(KST) | 과금 시작 시점과 비용 | 정리 후 조회 결과 |
|---|---|---|---|---|
| EC2 | i-06d42a7760277bf92 | 16:09:56 | 실행 상태부터 시간에 비례, 중지 중 컴퓨팅 비용 없음 | 중지됨 · 종료 전 |
| 키페어 | codyssey-lab-key · key-006a77415dd4e6455 | 16:05:12.149 | 등록 자체 무료 | 등록 유지 |
| EBS gp3 8GiB | vol-00d28343329324b79 | 16:09:56.949 | 용량 확보부터 삭제까지, 중지 중에도 발생 | 사용 중 · 연결됨 |
| 보안 그룹 | sg-088a0f592e832e8b0 · launch-wizard-1 | 16:09:54 | 규칙 자체 무료 | 연결 유지 |
| 공인 IPv4 | 15.165.203.107 | 해당 없음 | 할당부터 반환까지 시간당 0.005달러 | 중지 시 연결 해제 |
| 기본 네트워크 인터페이스 | eni-0990418465e7f7c8b | 해당 없음 | 기본 인터페이스 자체 별도 요금 없음 | 종료 전 |
| IAM 실습 사용자 | arn:aws:iam::834099962121:user/codyssey-lab | 해당 없음 | 사용자 자체 무료 | 이력 확인에 사용 |
| Gemini 실습용 키 | codyssey-cloud-ai · codyssey-cloud-lab | 해당 없음 | 키 생성 자체 무료, 호출은 모델과 등급별 한도 적용 | 환경변수 해제 확인 |

## CloudTrail 이벤트

| 이벤트 | 시각(KST) | 실행한 사용자 | 인스턴스 ID | 이벤트 ID |
|---|---|---|---|---|
| RunInstances | 2026-12-17 16:09:56 | codyssey-lab | i-06d42a7760277bf92 | 3e887445-3db1-4671-be50-708fb0a11986 |
| TerminateInstances | 종료 전 | 미확인 | 미확인 | 미확인 |

서울 이벤트 기록에서 확인한 생성 행의 원문이다. 중지 요청인 `StopInstances`는 종료 요청과 구별해 [실행 기록](run-log.md)에 적었다.

```text
RunInstances
12월 17, 2026, 16:09:56 (UTC+09:00)
codyssey-lab
ec2.amazonaws.com
snap-057bfda6e8a5b8794, vpc-00ab24edcaf8577f1, ami-092b1329d209924aa, eni-0990418465e7f7c8b, i-06d42a7760277bf92, codyssey-lab-key, sg-088a0f592e832e8b0, launch-wizard-1, subnet-011827d91975f72b9
```

## 비용 확인

한 시간 기준으로 컴퓨터 약 0.013달러, 공인 주소 0.005달러, 기본 성능 디스크 약 0.001~0.002달러로 잡으면 약 0.02달러다. 기본 성능을 넘는 추가 용량이나 처리량은 설정하지 않았다. 무료 플랜 크레딧, 세금과 전송량 적용 전 추정치이며 실제 청구액은 미확인이다.

2026-12-17 기준 참고 자료 · [EC2](https://aws.amazon.com/ec2/pricing/on-demand/) · [중지와 시작](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/Stop_Start.html) · [EBS](https://aws.amazon.com/ebs/pricing/) · [IPv4와 VPC](https://aws.amazon.com/vpc/pricing/) · [IAM](https://aws.amazon.com/iam/) · [Gemini](https://ai.google.dev/gemini-api/docs/pricing)
