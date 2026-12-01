project_name = "cloud5"
environment  = "prod"
owner        = "samar" # <- put your name
aws_region   = "us-east-1"
vpc_cidr     = "10.22.0.0/16"
az_count     = 2

# prod: one NAT Gateway PER AZ (highly available, the most expensive option).
# Only apply this in the Learner Lab if you really need to show it.
enable_nat_gateway = true
single_nat_gateway = false
enable_s3_endpoint = true
