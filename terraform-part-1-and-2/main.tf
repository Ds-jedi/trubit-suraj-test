resource "aws_vpc" "main" {
  cidr_block = "192.168.0.0/16"

  tags = {
    Name = "trubit-custom-vpc"
  }
}


resource "aws_subnet" "private_subnet_1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "192.168.1.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "private-subnet-1"
  }
}

resource "aws_subnet" "private_subnet_2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "192.168.2.0/24"
  availability_zone = "us-east-2b"
  tags = {
    Name = "private-subnet-2"
  }
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "192.168.3.0/24"
  availability_zone = "us-east-2a"

  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "192.168.4.0/24"
  availability_zone = "us-east-2b"
  tags = {
    Name = "public-subnet-2"
  }
}


## aws_internet_gateway

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "trubit-igw"
  }
}

#route table

resource "aws_vpc" "test" {
  cidr_block = "10.1.0.0/16"
}

resource "aws_route_table" "public_RT" {
  vpc_id = aws_vpc.main.id

  
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# route table association 

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public_subnet_1.id
  route_table_id = aws_route_table.public_RT.id
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.public_subnet_2.id
  route_table_id = aws_route_table.public_RT.id
}



###### RDS instance

resource "aws_db_instance" "postgres_rds" {
  allocated_storage    = 30
  db_name              = "mydb"
  engine               = "postgres"
  instance_class       = "db.t3.micro"
  username             = "foo"
  password             = "foobarbaz"
  skip_final_snapshot  = true
  db_subnet_group_name = aws_db_subnet_group.rds_private_subnet_group.id
  vpc_security_group_ids = ["aws_security_group.rds_sg.id"]
}

# subnet group 

resource "aws_db_subnet_group" "rds_private_subnet_group" {
  name       = "main"
  subnet_ids = [aws_subnet.private_subnet_1.id, aws_subnet.private_subnet_2.id]

  tags = {
    Name = "My DB subnet group"
  }
}


# RDS security Group 

resource "aws_security_group" "rds_sg" {
  name        = "RDS-sg"
  description = "Allow only VPC traffic"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "RDS-sg"
  }
}

# RDS ingress rules 

resource "aws_vpc_security_group_egress_rule" "allow_only_vpc" {
  security_group_id = aws_security_group.rds_sg.id
  cidr_ipv4         = "192.168.0.0/16"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

