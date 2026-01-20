module "asg" {
  source  = "terraform-aws-modules/autoscaling/aws"

  name = "trubit-asg"

  min_size         = 1
  max_size         = 3
  desired_capacity = 1

  vpc_zone_identifier = [
    aws_subnet.public_subnet_1.id,
    aws_subnet.public_subnet_2.id
  ]

  health_check_type = "EC2"

#target_group_arns = [
#  module.alb.target_groups["trubit-tg"].arn
#]

  traffic_source_attachments = {
    alb = {
      traffic_source_identifier = module.alb.target_groups["trubit-tg"].arn
      traffic_source_type       = "elbv2"
    }
  }
  # Launch Template
  launch_template_name        = "trubit-lt"
  launch_template_description = "Launch template for Trubit web servers"
  update_default_version      = true

  image_id      = data.aws_ami.amazon_linux_2023.id
  instance_type = "t3.micro"
  user_data     = local.user_data

  enable_monitoring = true
  ebs_optimized     = true

  tags = {
    Environment = "trubit"
    Name        = "trubit-web"
  }
}