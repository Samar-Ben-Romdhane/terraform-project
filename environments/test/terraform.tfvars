project_name = "cloud5"
environment  = "test"
owner        = "samar" # <- put your name
aws_region   = "us-east-1"
vpc_cidr     = "10.21.0.0/16"
az_count     = 2

# test: close to prod but reduced. ONE shared NAT Gateway to demonstrate controlled
# outbound access. It bills by the hour: destroy this environment right after the demo.
enable_nat_gateway = true
single_nat_gateway = true
enable_s3_endpoint = true
