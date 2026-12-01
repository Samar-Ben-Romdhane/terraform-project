# Module `load-balancer`

Creates an internet-facing Application Load Balancer in the public subnets, an HTTP
listener on port 80 and a target group with a health check. HTTPS is not enabled:
it needs a certificate and a domain name, which this project does not have.

An ALB with no registered instance answers `503 Service Temporarily Unavailable`: that is
expected until the `compute` module registers instances in the target group.

## Usage

```hcl
module "load_balancer" {
  source = "../../modules/load-balancer"

  name                  = "cloud5-dev"
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  app_port              = 80
  health_check_path     = "/"
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a | Name prefix `<project>-<environment>` |
| `vpc_id` | string | n/a | VPC of the target group |
| `public_subnet_ids` | list(string) | n/a | Public subnets (at least 2) |
| `alb_security_group_id` | string | n/a | Security group of the ALB |
| `app_port` | number | `80` | Target group port |
| `health_check_path` | string | `/` | Health check path (200-399 means healthy) |
| `enable_deletion_protection` | bool | `false` | Deletion protection |
| `tags` | map(string) | `{}` | Extra tags |

## Outputs

| Name | Description |
|---|---|
| `alb_arn` | ALB ARN |
| `alb_dns_name` | ALB public DNS name |
| `alb_zone_id` | ALB hosted zone ID |
| `target_group_arn` | Target group ARN (used by the Auto Scaling Group) |

## Cost

An ALB bills by the hour (about 0.02 USD per hour plus usage) as long as it exists.
