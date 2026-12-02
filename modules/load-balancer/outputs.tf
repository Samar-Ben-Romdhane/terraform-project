output "alb_arn" {
  description = "ARN of the Load Balancer"
  value       = aws_lb.this.arn
}

output "alb_dns_name" {
  description = "Public DNS name of the Load Balancer (the application URL)"
  value       = aws_lb.this.dns_name
}

output "alb_zone_id" {
  description = "Route 53 zone ID of the Load Balancer (for an alias record)"
  value       = aws_lb.this.zone_id
}

output "target_group_arn" {
  description = "ARN of the target group (for the Auto Scaling Group)"
  value       = aws_lb_target_group.app.arn
}
