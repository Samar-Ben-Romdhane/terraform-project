# Module `security`

Creates the three security groups of the platform and chains them so that each tier
only accepts traffic from the tier in front of it.

```
Internet --HTTP 80--> ALB --app_port--> application instances --db_port--> database
```

| Security group | Inbound | Outbound |
|---|---|---|
| `<name>-alb-sg` | HTTP 80 from `alb_ingress_cidrs` (default: Internet) | `app_port` to the app SG |
| `<name>-app-sg` | `app_port` from the ALB SG only | 80 and 443 to anywhere, `db_port` to the DB SG |
| `<name>-db-sg` | `db_port` from the app SG only | none |

No SSH rule exists on purpose (see `docs/security.md`). IAM roles are not created here:
the Learner Lab forbids IAM, so the `compute` module reuses `LabInstanceProfile`.

## Usage

```hcl
module "security" {
  source = "../../modules/security"

  name              = "cloud5-dev"
  vpc_id            = module.network.vpc_id
  app_port          = 80
  db_port           = 3306
  alb_ingress_cidrs = ["0.0.0.0/0"]
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a | Name prefix `<project>-<environment>` |
| `vpc_id` | string | n/a | VPC of the security groups |
| `app_port` | number | `80` | Application port (ALB to instances) |
| `db_port` | number | `3306` | Database port |
| `alb_ingress_cidrs` | list(string) | `["0.0.0.0/0"]` | CIDRs allowed to reach the ALB |
| `tags` | map(string) | `{}` | Extra tags |

## Outputs

| Name | Description |
|---|---|
| `alb_security_group_id` | ALB security group |
| `app_security_group_id` | Application instances security group |
| `db_security_group_id` | Database security group |
