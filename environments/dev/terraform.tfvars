project_name = "cloud5"
environment  = "dev"
owner        = "samar" # <- put your name
aws_region   = "us-east-1"
vpc_cidr     = "10.20.0.0/16"
az_count     = 2

# dev: minimal sizing, no NAT Gateway (it costs money). Private instances reach S3
# and the Amazon Linux package repositories through the free S3 gateway endpoint.
enable_nat_gateway = false
single_nat_gateway = true
enable_s3_endpoint = true
