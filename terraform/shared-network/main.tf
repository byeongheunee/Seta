# VPC
data "aws_vpc" "main" {
  id = "vpc-0f921b658d8bb8dd2"
}

# Internet Gateway
data "aws_internet_gateway" "gw" {
  internet_gateway_id = "igw-0600a5d5ee020840a"
}

# Public Subnets (MSK, EMR 포함 - NAT Gateway 비용 절약)
data "aws_subnet" "public_2a" {
  id = "subnet-0a1dc40c682469b68"  # ap-northeast-2a, Public, 10.0.0.0/20
}

data "aws_subnet" "public_2b" {
  id = "subnet-0d9763f8767bafd3c"  # ap-northeast-2b, Public, 10.0.16.0/20
}

data "aws_subnet" "private_2a" {
  id = "subnet-00b5f487ac3376222"  # ap-northeast-2a, Private, 10.0.128.0/20
}

data "aws_subnet" "private_2b" {
  id = "subnet-012d90ffc92221f3f"  # ap-northeast-2b, Private, 10.0.144.0/20
}

# Route Table들은 필요 시 참고용
# data "aws_route_table" "public" {
#   route_table_id = "rtb-0f1baea0a73a582f8"
# }

