module "alb" {
  source = "terraform-aws-modules/alb/aws"

  name   = "trubit-alb"
  vpc_id = aws_vpc.main.id
  subnets = [
    aws_subnet.public_subnet_1.id,
    aws_subnet.public_subnet_2.id
  ]

  security_group_ingress_rules = {
    http = {
      from_port   = 80
      to_port     = 80
      ip_protocol = "tcp"
      description = "HTTP web traffic"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  security_group_egress_rules = {
    all = {
      ip_protocol = "-1"
      cidr_ipv4   = "0.0.0.0/0"
    }
  }

  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward = {
        target_group_key = "trubit-tg"
      }
    }
  }

  target_groups = {
    trubit-tg = {
      name_prefix = "trubit"
      protocol    = "HTTP"
      port        = 80
      target_type = "instance"
      create_attachment = false
      health_check = {
        enabled           = true
        path              = "/"
        protocol          = "HTTP"
        port              = "traffic-port"
        healthy_threshold = 2
        interval          = 10
        matcher           = "200"
      }
    }
  }

  tags = {
    Environment = "trubit"
    Layer       = "Application"
  }
}
