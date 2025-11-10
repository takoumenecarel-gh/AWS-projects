# Route53 Hosted Zone (uncomment if creating a new zone)
# resource "aws_route53_zone" "main" {
#   name = var.domain_name
#
#   tags = {
#     Name = var.domain_name
#     env  = var.environment
#     team = var.team
#   }
# }

# Data source for existing hosted zone (uncomment to use existing zone)
 data "aws_route53_zone" "main" {
   name         = var.domain_name
   private_zone = false
 }

 #ACM Certificate for domain
 resource "aws_acm_certificate" "cert" {
   domain_name       = "*.${var.domain_name}"
   validation_method = "DNS"

   subject_alternative_names = [
     var.domain_name
   ]

   tags = {
     Name = "utc-certificate"
     env  = var.environment
     team = var.team
   }

   lifecycle {
     create_before_destroy = true
   }
 }

# Route53 record for ACM certificate validation
 resource "aws_route53_record" "cert_validation" {
   for_each = {
     for dvo in aws_acm_certificate.cert.domain_validation_options : dvo.domain_name => {
       name   = dvo.resource_record_name
       record = dvo.resource_record_value
       type   = dvo.resource_record_type
     }
   }

   allow_overwrite = true
   name            = each.value.name
   records         = [each.value.record]
   ttl             = 60
   type            = each.value.type
   zone_id         = data.aws_route53_zone.main.zone_id
 }

 # ACM Certificate Validation
 resource "aws_acm_certificate_validation" "cert" {
   certificate_arn         = aws_acm_certificate.cert.arn
   validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
 }

 # Route53 A Record for ALB (subdomain)
 resource "aws_route53_record" "learning" {
   zone_id = data.aws_route53_zone.main.zone_id
   name    = "learning.${var.domain_name}"
   type    = "A"

   alias {
     name                   = aws_lb.utc_alb.dns_name
     zone_id                = aws_lb.utc_alb.zone_id
     evaluate_target_health = true
   }
 }
