# MSK 전용 보안그룹
resource "aws_security_group" "msk_sg" {
  name        = "seta-msk-sg"
  description = "Security group for MSK cluster"
  vpc_id      = data.aws_vpc.main.id

  # Kafka 브로커 포트 (VPC 내부)
  ingress {
    description = "Kafka Broker - VPC Internal"
    from_port   = 9092
    to_port     = 9094
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  # Kafka 브로커 포트 (SSAFY 서버) - 추후 실제 IP로 제한
  ingress {
    description = "Kafka Broker - SSAFY Servers"
    from_port   = 9092
    to_port     = 9094
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # TODO: SSAFY 실제 IP로 변경
  }

  # Zookeeper 포트 (VPC 내부만)
  ingress {
    description = "Zookeeper"
    from_port   = 2181
    to_port     = 2181
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "SETA-MSK-SG"
    Environment = var.environment
  }
}

# EMR 전용 보안그룹
resource "aws_security_group" "emr_sg" {
  name        = "seta-emr-sg"
  description = "Security group for EMR cluster"
  vpc_id      = data.aws_vpc.main.id

  # Spark Master 포트 (VPC 내부)
  ingress {
    description = "Spark Master - VPC Internal"
    from_port   = 7077
    to_port     = 7077
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  # Spark Master 포트 (SSAFY 서버) - 추후 실제 IP로 제한
  ingress {
    description = "Spark Master - SSAFY Servers"
    from_port   = 7077
    to_port     = 7077
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # TODO: SSAFY 실제 IP로 변경
  }

  # Spark Web UI
  ingress {
    description = "Spark Web UI"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Spark Worker 통신 포트
  ingress {
    description = "Spark Worker Communication"
    from_port   = 8081
    to_port     = 8082
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  # SSH 접근 (관리용)
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  # EMR 클러스터 간 통신
  ingress {
    description = "EMR Cluster Communication"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "SETA-EMR-SG"
    Environment = var.environment
  }
}

# 데이터베이스 보안그룹 (RDS, Redis 등)
resource "aws_security_group" "database_sg" {
  name        = "seta-database-sg"
  description = "Security group for databases"
  vpc_id      = data.aws_vpc.main.id

  # PostgreSQL 포트 (VPC 내부만)
  ingress {
    description = "PostgreSQL"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  # Redis 포트 (VPC 내부만)
  ingress {
    description = "Redis"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "SETA-Database-SG"
    Environment = var.environment
  }
}