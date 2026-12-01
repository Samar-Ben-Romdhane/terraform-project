# Module `network`

Creates the network layer of the platform: VPC, public / private-app / private-db
subnets spread over several Availability Zones, Internet Gateway, optional NAT
Gateway(s), one route table per private-app AZ, an isolated route table for the
database tier, and an optional free S3 gateway endpoint.

## Subnet layout

With a `/16` VPC and the default `subnet_newbits = 8` (example: `10.20.0.0/16`):

| Tier | AZ A | AZ B | Internet access |
|---|---|---|---|
| public | 10.20.1.0/24 | 10.20.2.0/24 | Internet Gateway |
| private app | 10.20.11.0/24 | 10.20.12.0/24 | NAT Gateway (if enabled) / S3 endpoint |
| private db | 10.20.21.0/24 | 10.20.22.0/24 | none |

## Usage

```hcl
module "network" {
  source = "../../modules/network"

  name       = "cloud5-dev"
  aws_region = "us-east-1"
  vpc_cidr   = "10.20.0.0/16"
  az_count   = 2

  enable_nat_gateway = false
  single_nat_gateway = true
  enable_s3_endpoint = true
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a | Name prefix `<project>-<environment>` |
| `aws_region` | string | n/a | Region (S3 endpoint service name) |
| `vpc_cidr` | string | n/a | VPC CIDR block (validated) |
| `az_count` | number | `2` | Number of AZs, 2 or 3 |
| `subnet_newbits` | number | `8` | Extra prefix bits per subnet |
| `enable_nat_gateway` | bool | `false` | Create NAT Gateway(s) (costs money) |
| `single_nat_gateway` | bool | `true` | One shared NAT instead of one per AZ |
| `enable_s3_endpoint` | bool | `true` | Create the S3 gateway endpoint |
| `tags` | map(string) | `{}` | Extra tags |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | VPC ID |
| `vpc_cidr_block` | VPC CIDR |
| `availability_zones` | AZs in use |
| `public_subnet_ids` | Public subnets (Load Balancer) |
| `private_app_subnet_ids` | Private subnets (Auto Scaling Group) |
| `private_db_subnet_ids` | Private subnets (RDS subnet group, built by the `database` module) |
| `nat_public_ips` | NAT public IPs (empty if disabled) |
