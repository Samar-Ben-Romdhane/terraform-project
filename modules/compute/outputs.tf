output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.this.name
}

output "launch_template_id" {
  description = "ID of the Launch Template"
  value       = aws_launch_template.this.id
}

output "ami_id" {
  description = "AMI used by the instances (latest Amazon Linux 2023 at plan time)"
  value       = data.aws_ami.al2023.id
}
