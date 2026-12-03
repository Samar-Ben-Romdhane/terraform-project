# Module `compute`

Creates the application tier: a Launch Template, an Auto Scaling Group that spreads
instances over the private subnets (so over several Availability Zones), registers them in the
Load Balancer target group, and a CPU target-tracking scaling policy.

The instances run the demo application passed in `app_source` (`app/server.py` at the root of the
repository). The module embeds it in the user data and starts it as a systemd service under an
unprivileged user. The app only needs Python 3, already present on Amazon Linux 2023, so no package
is downloaded at boot. Its page shows the host name, instance ID and Availability Zone, so refreshing
the Load Balancer URL shows the requests being spread over several servers.

Security choices: private subnets (no public IP), only the Load Balancer can reach the instances,
IMDSv2 required, no SSH, service hardened with systemd (`NoNewPrivileges`, `ProtectSystem=strict`).
The Learner Lab forbids creating IAM roles, so the existing `LabInstanceProfile` is used.

## Usage

```hcl
module "compute" {
  source = "../../modules/compute"

  name                  = "cloud5-dev"
  private_subnet_ids    = module.network.private_app_subnet_ids
  app_security_group_id = module.security.app_security_group_id
  target_group_arn      = module.load_balancer.target_group_arn

  app_source  = file("${path.module}/../../app/server.py")
  app_port    = 80
  app_version = "1.0.0"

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
| `app_source` | string | n/a | Python source code of the application |
| `app_port` | number | `80` | Port of the application |
| `app_version` | string | `1.0.0` | Version label shown by the app |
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

- Changing `app_source` or `app_version` creates a new Launch Template version, and the Auto Scaling
  Group uses it for every instance it launches from then on. Existing instances are **not** replaced
  automatically: the Learner Lab policy denies `autoscaling:StartInstanceRefresh`, so Terraform's
  `instance_refresh` cannot be used. Replace the servers by hand, one at a time: terminate one
  instance, wait until its replacement is `healthy` in the target group, then terminate the next.
- The number of instances is driven by `min_size`; the desired capacity is left to the scaling
  policy, so Terraform never fights it.
