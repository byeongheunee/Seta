# VPC 기본 정보
output "vpc_id" {
  description = "SETA VPC ID"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "SETA VPC CIDR block"
  value       = aws_vpc.main.cidr_block
}

# 서브넷 정보 - MSK용 (인덱스 1,2 사용)
output "msk_subnet_ids" {
  description = "MSK 클러스터용 서브넷 ID 리스트"
  value       = [aws_subnet.public[1].id, aws_subnet.public[2].id]
}

# 서브넷 정보 - EMR용 (인덱스 3,4 사용)  
output "emr_subnet_ids" {
  description = "EMR 클러스터용 서브넷 ID 리스트"
  value       = [aws_subnet.public[3].id, aws_subnet.public[4].id]
}

# 보안그룹 정보
output "msk_security_group_id" {
  description = "MSK 클러스터용 보안그룹 ID"
  value       = aws_security_group.msk_sg.id
}

output "emr_security_group_id" {
  description = "EMR 클러스터용 보안그룹 ID"
  value       = aws_security_group.emr_sg.id
}

output "database_security_group_id" {
  description = "데이터베이스용 보안그룹 ID"
  value       = aws_security_group.database_sg.id
}

# 팀원들을 위한 종합 정보
output "team_collaboration_info" {
  description = "팀원들이 클러스터 생성 시 사용할 정보"
  value = {
    vpc_id = aws_vpc.main.id
    region = "ap-northeast-2"
    
    kafka_team = {
      subnet_ids         = [aws_subnet.public[1].id, aws_subnet.public[2].id]
      security_group_id  = aws_security_group.msk_sg.id
      availability_zones = ["ap-northeast-2a", "ap-northeast-2c"]
      purpose           = "MSK Cluster"
    }
    
    spark_team = {
      subnet_ids         = [aws_subnet.public[3].id, aws_subnet.public[4].id]
      security_group_id  = aws_security_group.emr_sg.id
      availability_zones = ["ap-northeast-2a", "ap-northeast-2c"]
      purpose           = "EMR Cluster"
    }
  }
}

# 연결 테스트용 정보
output "connection_test_endpoints" {
  description = "연결 테스트에 필요한 엔드포인트 정보"
  value = {
    kafka_ports = ["9092", "9093", "9094"]
    spark_ports = ["7077", "8080", "8081"]
    vpc_cidr    = aws_vpc.main.cidr_block
  }
}

# 디버깅용 서브넷 상세 정보
output "subnet_details" {
  description = "모든 서브넷의 상세 정보"
  value = {
    for i, subnet in aws_subnet.public : i => {
      id                = subnet.id
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
      purpose          = subnet.tags.Purpose
    }
  }
}