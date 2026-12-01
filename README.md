# Terraform Cloud Project: highly available web platform on AWS with CI/CD

> Project **Terraform 5 – Infrastructure Cloud avec CI/CD**, built step by step.
> **Status: Part 1 of 6 (foundation).**

## 1. Description and architecture

A web application reachable from the Internet, running on instances in private
subnets behind an Application Load Balancer, with a private RDS database, an S3
bucket, a remote Terraform state, and a CI/CD pipeline. Three environments
(`dev`, `test`, `prod`) share the same modules.

```
Developers -> Git -> CI/CD pipeline -> Terraform -> AWS
                                                     |- Network (VPC, subnets, IGW, NAT)
                                                     |- Load Balancer (ALB)
                                                     |- Auto Scaling (Launch Template + ASG)
                                                     |- Database (RDS, private)
                                                     '- Storage (S3)
```

| Part | Content | Status |
|---|---|---|
| 1 | Repository, remote state bootstrap, **network** module, dev/test/prod | **done** |
| 2 | `security` (Security Groups) + `load-balancer` (ALB, listener, target group) | todo |
| 3 | `compute` (Launch Template, Auto Scaling Group, user_data) | todo |
| 4 | `database` (RDS + subnet group) + `storage` (S3) | todo |
| 5 | CI/CD (GitHub Actions: fmt, init, validate, plan, gated apply) | todo |
| 6 | Tests, cost estimate, architecture diagram, report, demo | todo |

## 2. Prerequisites

- Terraform **>= 1.11** (the S3 backend uses `use_lockfile`, which needs 1.10+; stable since 1.11)
- Git, and the AWS CLI (optional)
- An AWS account: this project targets the **AWS Academy Learner Lab**

## 3. Authentication (no secret in the repository)

Credentials are exported as environment variables in your shell. They are never written
in a `.tf` or `.tfvars` file. In the Learner Lab, open **AWS Details > Show** and copy the
**three** values (they expire when the session ends):

```bash
export AWS_ACCESS_KEY_ID="..."
export AWS_SECRET_ACCESS_KEY="..."
export AWS_SESSION_TOKEN="..."
export AWS_DEFAULT_REGION="us-east-1"
```

## 4. Procedure

```bash
# 4.1 Create the remote state bucket (once per account)
cd bootstrap
terraform init
terraform apply
export TF_STATE_BUCKET="$(terraform output -raw state_bucket_name)"

# 4.2 Deploy an environment (start with dev)
cd ../environments/dev
terraform init -backend-config="bucket=${TF_STATE_BUCKET}"
terraform fmt -recursive ../..
terraform validate
terraform plan
terraform apply

# 4.3 Destroy when done (always destroy test right after the demo)
terraform destroy
```

Teardown order at the very end: environments first, `bootstrap/` last (the versioned
bucket must be emptied, old versions included, before it can be deleted).

## 5. Modules

| Module | Role | Status |
|---|---|---|
| `network` | VPC, subnets, Internet Gateway, routing, private egress | done ([README](modules/network/README.md)) |
| `security` | Security Groups, minimal rules | todo |
| `load-balancer` | ALB, listeners, target groups, health checks | todo |
| `compute` | Launch Template, Auto Scaling Group, policies | todo |
| `database` | RDS, subnet group, parameters, security | todo |
| `storage` | S3, versioning, encryption, lifecycle | todo |

Repository layout: `bootstrap/` (remote state, local state, run once), `modules/`,
`environments/{dev,test,prod}/` (one folder and one state file each), `scripts/`, `docs/`,
`.github/workflows/`.

## 6. Variables and main outputs

Variables (see `terraform.tfvars.example`): `project_name`, `environment`, `owner`,
`aws_region`, `vpc_cidr`, `az_count`, `enable_nat_gateway`, `single_nat_gateway`,
`enable_s3_endpoint`. Sizing variables (`instance_type`, `min_size`, `max_size`,
`db_instance_class`) arrive in later parts.

Main outputs: `vpc_id`, `availability_zones`, `public_subnet_ids`,
`private_app_subnet_ids`, `private_db_subnet_ids`, `nat_public_ips`.

| Environment | VPC CIDR | NAT Gateways |
|---|---|---|
| dev | 10.20.0.0/16 | none (S3 endpoint only) |
| test | 10.21.0.0/16 | 1 shared |
| prod | 10.22.0.0/16 | 1 per AZ |

Conventions: names `<project>-<environment>-<resource>`; mandatory tags `Project`,
`Environment`, `Owner`, `ManagedBy` (set once through the provider `default_tags`).

## 7. CI/CD

To be completed in Part 5.

## 8. Costs and known limits

| Resource | Cost |
|---|---|
| VPC, subnets, route tables, Internet Gateway, S3 gateway endpoint | Free |
| NAT Gateway (+ its Elastic IP) | Hourly + data charges |
| S3 state bucket | Negligible |

Known limits (Learner Lab):

- **No IAM**: the Learner Lab does not allow creating IAM roles or policies. Later parts reuse
  the pre-existing `LabRole` / `LabInstanceProfile`, so "least-privilege IAM roles" is
  documented as a limitation, not implemented.
- **State access control**: the bucket is private, encrypted, versioned and TLS-only, but
  restricting it to specific principals would require IAM, so access is limited to the
  credentials of the account.
- `required_version >= 1.11` is higher than the 1.6 shown in the project example, because the
  required `use_lockfile` backend option needs it.

## 9. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `ExpiredToken` / `InvalidClientTokenId` | Learner Lab session expired: re-export the 3 credentials |
| `Error: No valid credential sources found` | `AWS_SESSION_TOKEN` is missing |
| `terraform init` asks for a bucket | Forgot `-backend-config="bucket=${TF_STATE_BUCKET}"` |
| `BucketAlreadyExists` in bootstrap | Name taken: change `project_name` |
| `AccessDenied` on the VPC endpoint | Not allowed in your lab: set `enable_s3_endpoint = false` |
| `terraform fmt -check` fails | Run `terraform fmt -recursive` and commit |
| Bucket gone after a lab reset | Re-run `bootstrap/` |
