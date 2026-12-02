# Module `compute`

Creates the application tier: a Launch Template, an Auto Scaling Group that spreads
instances over the private subnets (so over several Availability Zones), registers them in the
Load Balancer target group, and a CPU target-tracking scaling policy.

The instances run a small nginx server (`templates/user_data.sh.tftpl`). Its page shows the
host name, the instance ID and the Availability Zone, so refreshing the Load Balancer URL shows
the requests being spread over several servers.

Security choices: private subnets (no public IP), only the Load Balancer can reach them,
IMDSv2 required, no SSH. The Learner Lab forbids creating IAM roles, so the existing
`LabInstanceProfile` is used.

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  name                  = "cloud5-dev"
  private_subnet_ids    = module.network.private_app_subnet_ids
  app_security_group_id = module.security.app_security_group_id
  target_group_arn      = module.load_balancer.target_group_arn

  instance_type = "t3.micro"
  min_size      = 2
  max_size      = 4

  tags = local.common_tags
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a | Name prefix `<project>-<environment>` |
| `private_subnet_ids` | list(string) | n/a | Private app subnets (at least 2) |
| `app_security_group_id` | string | n/a | Security group of the instances |
| `target_group_arn` | string | n/a | Target group to register in |
| `instance_type` | string | `t3.micro` | EC2 instance type |
| `min_size` | number | `2` | Minimum and initial number of instances |
| `max_size` | number | `4` | Maximum number of instances |
| `instance_profile_name` | string | `LabInstanceProfile` | Existing instance profile |
| `health_check_grace_period` | number | `120` | Grace period in seconds |
| `cpu_target_percent` | number | `60` | Target average CPU |
| `tags` | map(string) | `{}` | Tags for instances and volumes |

## Outputs

| Name | Description |
|---|---|
| `autoscaling_group_name` | Auto Scaling Group name |
| `launch_template_id` | Launch Template ID |
| `ami_id` | AMI in use |

## Notes

- The number of instances is driven by `min_size`: raising it temporarily makes the group add
  instances (the "Auto Scaling" test), lowering it lets the group scale back in.
- A change of user data creates a new Launch Template version and the group replaces its
  instances one by one (instance refresh).
