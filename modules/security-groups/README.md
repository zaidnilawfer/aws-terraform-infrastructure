# Security groups module

Three-tier security groups for a load-balanced web app:

```mermaid
flowchart LR
    I((Internet)) -- "80 / 443" --> ALB[alb SG]
    ALB -- "app_port" --> APP[app SG]
    APP -- "db_port" --> DB[db SG]
    APP -- "443 out" --> EXT((AWS APIs /<br/>registries))
```

```hcl
module "security_groups" {
  source = "../../modules/security-groups"

  name     = "zn-dev"
  vpc_id   = module.vpc.vpc_id
  app_port = 8080
  db_port  = 3306
}
```

| Input | Default | Notes |
| --- | --- | --- |
| `name` | – | Prefix for SG names |
| `vpc_id` | – | Target VPC |
| `alb_ingress_cidrs` | `["0.0.0.0/0"]` | Restrict to office or VPN ranges for internal apps |
| `app_port` | `8080` | Container port |
| `db_port` | `3306` | 3306 MySQL, 5432 PostgreSQL |
| `tags` | `{}` | Merged into every SG |

Outputs: `alb_security_group_id`, `app_security_group_id`, `db_security_group_id`.

## Design notes

- **Tiers reference security groups, not CIDRs.** "Only the ALB may reach the
  app" stays true however many tasks run or which subnet they land in.
- **One resource per rule.** It uses `aws_vpc_security_group_ingress_rule` /
  `egress_rule` rather than inline rules, so adding a rule never forces
  the whole group to be rewritten, and each rule gets its own description.
- **No default allow-all egress.** The app only gets HTTPS out plus the
  database port. The database has no egress at all.
- **`create_before_destroy`.** A replacement group exists before the old one
  is detached, which avoids "DependencyViolation" errors and downtime.
