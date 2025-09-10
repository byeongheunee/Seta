# VPC 기본 정보
output "vpc_id" {
  description = "SETA VPC ID"
  value       = data.aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "SETA VPC CIDR block"
  value       = data.aws_vpc.main.cidr_block
}

output "internet_gateway_id" {
    description = "SETA Internet Gateway ID"
    value = data.aws_internet_gateway.gw.id
}

# 서브넷 정보 - MSK용 (public subnet 사용)
output "msk_subnet_ids" {
  description = "MSK 클러스터용 서브넷 ID 리스트"
  value = [
    data.aws_subnet.public_2a.id,
    data.aws_subnet.public_2b.id
  ]
}

# 서브넷 정보 - EMR용 (public subnet 사용)  
output "emr_subnet_ids" {
  description = "EMR 클러스터용 서브넷 ID 리스트"
  value = [
    data.aws_subnet.public_2a.id,
    data.aws_subnet.public_2b.id
  ]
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
    vpc_id = data.aws_vpc.main.id
    region = "ap-northeast-2"
    
    kafka_team = {
      subnet_ids = [
        data.aws_subnet.public_2a.id,
        data.aws_subnet.public_2b.id
      ]
      security_group_id  = aws_security_group.msk_sg.id
      availability_zones = ["ap-northeast-2a", "ap-northeast-2b"]
      purpose           = "MSK Cluster"
    }
    
    spark_team = {
      subnet_ids = [
        data.aws_subnet.public_2a.id,
        data.aws_subnet.public_2b.id
      ]
      security_group_id  = aws_security_group.emr_sg.id
      availability_zones = ["ap-northeast-2a", "ap-northeast-2b"]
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
    vpc_cidr    = data.aws_vpc.main.cidr_block
  }
}

# 기존 환경 상세 정보
output "existing_subnet_details" {
  description = "기존 서브넷들의 상세 정보"
  value = {
    public_subnets = {
      subnet_2a = {
        id                = data.aws_subnet.public_2a.id
        cidr_block        = data.aws_subnet.public_2a.cidr_block
        availability_zone = data.aws_subnet.public_2a.availability_zone
        purpose          = "MSK + EMR 공용"
      }
      subnet_2b = {
        id                = data.aws_subnet.public_2b.id
        cidr_block        = data.aws_subnet.public_2b.cidr_block
        availability_zone = data.aws_subnet.public_2b.availability_zone
        purpose          = "MSK + EMR 공용"
      }
    }
    private_subnets = {
      subnet_2a = {
        id                = data.aws_subnet.private_2a.id
        cidr_block        = data.aws_subnet.private_2a.cidr_block
        availability_zone = data.aws_subnet.private_2a.availability_zone
        purpose          = "Future Use"
      }
      subnet_2b = {
        id                = data.aws_subnet.private_2b.id
        cidr_block        = data.aws_subnet.private_2b.cidr_block
        availability_zone = data.aws_subnet.private_2b.availability_zone
        purpose          = "Future Use"
      }
    }
  }
}