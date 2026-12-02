# Security choices

## Network flow

```
Internet --HTTP 80--> ALB --app_port--> instances (private subnets) --db_port--> database (private subnets)
```

| Rule | Implementation | Spec requirement (section 8) |
|---|---|---|
| ALB accepts HTTP from the Internet | `alb-sg` inbound 80 from `0.0.0.0/0` | Load Balancer accepts HTTP/HTTPS from the Internet |
| Instances accept web traffic only from the ALB | `app-sg` inbound `app_port` from `alb-sg` | Same |
| Database accepts connections only from the app tier | `db-sg` inbound `db_port` from `app-sg`, no outbound rule | Same |
| Database not reachable from the Internet | Private DB subnets with no Internet route and no public IP | Results: RDS not directly accessible |
| Instances not reachable from the Internet | Private subnets, no public IP, only the ALB security group may connect | Same |
| Instance metadata hardened | Launch Template requires IMDSv2 (`http_tokens = "required"`) | Same |
| No password or secret in Git | `.gitignore`, sensitive values via `TF_VAR_*` or CI secrets | Same |
| Limited administrative access | No SSH rule at all; instances are in private subnets | Same |
| Public S3 access blocked | Public access block on the state bucket (see `scripts/bootstrap-state.sh`) | Same |
| Encryption | State bucket encrypted, `encrypt = true` in the backend, TLS-only bucket policy | Same |

## Known limits (AWS Learner Lab)

- **HTTP only**: HTTPS needs an ACM certificate and a domain name, which this project does not have.
- **IAM**: the lab forbids creating roles and policies, so instances use the pre-existing
  `LabInstanceProfile` instead of a dedicated least-privilege role.
- **State bucket**: created by a CLI script, because an organisation policy blocks the Terraform
  S3 bucket resource in this lab.
