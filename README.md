# SETA Infrastructure

AI 기반 에너지 절감 플랫폼 **SETA (Save Earth Through AI)**의 AWS 네트워크 인프라 구성 코드입니다.  
Terraform을 사용하여 VPC, 서브넷, 보안그룹 등 공통 네트워크 리소스를 관리합니다.

## 아키텍처 개요

```
SSAFY Server 1 (웹) ←→ AWS VPC ←→ MSK (Kafka)
SSAFY Server 2 (AI) ←→         ←→ EMR (Spark)
```

- VPC 내부에서 모든 구성 요소가 통신
- SSAFY 서버와 AWS 클러스터 간 보안그룹 설정으로 연결

## 프로젝트 구조

```
seta-infrastructure/
├── terraform/shared-network/
│   ├── main.tf              # VPC, 서브넷, 라우팅
│   ├── security-groups.tf   # 보안그룹 설정
│   ├── outputs.tf           # 팀원 정보 출력
│   ├── variables.tf         # 변수 정의
│   └── provider.tf          # AWS 설정
├── .gitignore
└── README.md
```

## 사용 방법

### 1. AWS CLI 설정
```bash
aws configure
# Region: ap-northeast-2 (서울)
```

### 2. Terraform 실행
```bash
cd terraform/shared-network

# 초기화
terraform init

# 배포 계획 확인
terraform plan

# 인프라 생성
terraform apply
```

### 3. 팀원 정보 확인
```bash
terraform output team_collaboration_info
```

## 팀원 정보 제공

### Kafka 팀원용
- VPC ID: `terraform output vpc_id`
- MSK 서브넷: `terraform output msk_subnet_ids`
- 보안그룹: `terraform output msk_security_group_id`

### Spark 팀원용  
- VPC ID: `terraform output vpc_id`
- EMR 서브넷: `terraform output emr_subnet_ids`
- 보안그룹: `terraform output emr_security_group_id`

## 보안 주의사항

- `terraform.tfvars` 파일은 Git에 업로드되지 않음
- 실제 리소스 ID는 팀 내부 채널로 공유
- 모든 리소스에 Project=SETA 태그 적용

## 리소스 구성

- **VPC**: 10.0.0.0/16
- **서브넷**: 5개 (모두 Public)
- **보안그룹**: MSK, EMR, Database용
- **포트 개방**: 9092-9094 (Kafka), 7077 (Spark), 8080 (Web UI)

## 완료 체크리스트

- [ ] `terraform apply` 성공
- [ ] 팀원에게 네트워크 정보 공유
- [ ] SSAFY 서버 UFW 포트 개방
- [ ] 클러스터 간 연결 테스트