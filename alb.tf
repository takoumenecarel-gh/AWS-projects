# Target Group
resource "aws_lb_target_group" "utc_tg" {
  name     = "utc-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.utc_vpc.id

  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200"
  }

  tags = {
    Name = "utc-target-group"
    env  = var.environment
    team = var.team
  }
}

# Register targets
resource "aws_lb_target_group_attachment" "app_server_1a" {
  target_group_arn = aws_lb_target_group.utc_tg.arn
  target_id        = aws_instance.app_server_1a.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "app_server_1b" {
  target_group_arn = aws_lb_target_group.utc_tg.arn
  target_id        = aws_instance.app_server_1b.id
  port             = 80
}

resource "aws_lb_target_group_attachment" "app_server_1c" {
  target_group_arn = aws_lb_target_group.utc_tg.arn
  target_id        = aws_instance.app_server_1c.id
  port             = 80
}

# Application Load Balancer
resource "aws_lb" "utc_alb" {
  name               = "utc-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb_sg.id]
  subnets            = [
    aws_subnet.public_1a.id,
    aws_subnet.public_1b.id,
    aws_subnet.public_1c.id
  ]

  enable_deletion_protection = false

  tags = {
    Name = "utc-alb"
    env  = var.environment
    team = var.team
  }
}

# HTTP Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.utc_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.utc_tg.arn
  }
}

# HTTPS Listener (optional - requires ACM certificate)
 #Uncomment when certificate is available
 resource "aws_lb_listener" "https" {
   load_balancer_arn = aws_lb.utc_alb.arn
   port              = 443
   protocol          = "HTTPS"
   ssl_policy        = "ELBSecurityPolicy-2016-08"
   certificate_arn   = aws_acm_certificate.cert.arn

   default_action {
     type             = "forward"
     target_group_arn = aws_lb_target_group.utc_tg.arn
   }
   depends_on = [ aws_acm_certificate_validation.cert ]
 }
