# Module `database`

Creates a MySQL RDS instance in the private DB subnets, with its DB subnet group and a parameter
group. The database is **not publicly accessible**, its storage is encrypted, and its security group
(from the `security` module) only accepts connections from the application tier.

The master password is generated with `random_password`: it is never written in the code or in
`tfvars`, so it is not in Git. It is stored in the Terraform state, which is kept in a private,
encrypted S3 bucket. Read it when needed with `terraform output -raw db_password`.

Parameters enforced: `character_set_server = utf8mb4` and `require_secure_transport = 1`
(unencrypted connections are refused).

## Usage

```hcl
module "database" {
  source = "../../modules/database"

  name                  = "cloud5-dev"
  private_db_subnet_ids = module.network.private_db_subnet_ids
  db_security_group_id  = module.security.db_security_group_id
  port                  = 3306

  instance_class = "db.t3.micro"
  multi_az       = false
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | string | n/a | Name prefix `<project>-<environment>` |
| `private_db_subnet_ids` | list(string) | n/a | Private DB subnets (at least 2) |
| `db_security_group_id` | string | n/a | Database security group |
| `engine_version` | string | `8.4` | MySQL version (also selects the parameter group family) |
| `instance_class` | string | `db.t3.micro` | RDS instance class |
| `allocated_storage` | number | `20` | Storage in GiB |
| `db_name` | string | `appdb` | Initial database |
| `username` | string | `dbadmin` | Master user |
| `port` | number | `3306` | Database port |
| `multi_az` | bool | `false` | Standby replica in a second AZ |
| `storage_encrypted` | bool | `true` | Encryption at rest |
| `backup_retention_days` | number | `1` | Automated backup retention |
| `skip_final_snapshot` | bool | `true` | No final snapshot on destroy |
| `deletion_protection` | bool | `false` | Deletion protection |
| `tags` | map(string) | `{}` | Extra tags |

## Outputs

| Name | Description |
|---|---|
| `db_endpoint` | Database address (private) |
| `db_port` | Port |
| `db_name` | Initial database name |
| `db_username` | Master user |
| `db_password` | Generated password (sensitive) |
| `db_subnet_group_name` | DB subnet group |

## Notes

- Creating the instance takes 5 to 10 minutes; it bills by the hour while it exists.
- If the lab refuses the defaults, try `storage_encrypted = false`, or `engine_version = "8.0"`.
