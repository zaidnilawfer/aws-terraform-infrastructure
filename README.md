# AWS Terraform Infrastructure

![Terraform](https://github.com/zaidnilawfer/aws-terraform-infrastructure/actions/workflows/terraform.yml/badge.svg)
![Terraform](https://img.shields.io/badge/Terraform-1.9-7B42BC)
![AWS](https://img.shields.io/badge/AWS-ap--south--1-FF9900)

Modular Terraform for an AWS platform that hosts containerised web apps, such
as the [Ticketing system](https://github.com/zaidnilawfer/Ticketing-Serverside).
It follows production conventions: remote state with locking, reusable
modules, per-environment stacks, and CI that formats, validates, lints and
security-scans every change.

## Layout

```
.
├── bootstrap/            # S3 state bucket + DynamoDB lock table (applied once)
├── modules/
│   ├── vpc/              # Multi-AZ VPC, public/private subnets, optional NAT, flow logs
│   ├── security-groups/  # ALB -> app -> database tier security groups
│   └── ecr/              # Container registries: immutable tags, scanning, lifecycle
└── environments/
    └── dev/              # Dev stack composed from modules
```

## Architecture (current)

```mermaid
flowchart TB
    subgraph VPC["VPC 10.10.0.0/16"]
        direction LR
        subgraph AZa["AZ a"]
            PubA[Public subnet] --- PrivA[Private subnet]
        end
        subgraph AZb["AZ b"]
            PubB[Public subnet] --- PrivB[Private subnet]
        end
    end
    IGW[Internet Gateway] --- PubA & PubB
    SG["Security groups<br/>ALB → app → DB"] -.-> VPC
    State[(S3 state + DynamoDB lock)] -.-> VPC
```

## Usage

```bash
# 1. One-time: create the state backend
cd bootstrap
terraform init && terraform apply

# 2. Configure the environment backend
cd ../environments/dev
cp backend.hcl.example backend.hcl   # fill in from bootstrap outputs
cp terraform.tfvars.example terraform.tfvars

# 3. Plan and apply
terraform init -backend-config=backend.hcl
terraform plan -out=dev.tfplan
terraform apply dev.tfplan
```

## Design decisions

- **Partial backend config.** Bucket and table names stay out of git, so the
  code works in any AWS account.
- **NAT off by default in dev.** NAT gateways are the biggest fixed cost in a
  small VPC, so they're enabled per environment only when needed.
- **/20 subnet plan.** Public subnets use indexes 0–3 and private subnets
  8–11, which leaves space for a data tier without renumbering.
- **Tiered security groups.** The ALB, app and database groups only accept
  traffic from the tier in front, referenced by group ID. The database has no
  egress at all. See [the module README](modules/security-groups/README.md).
- **Immutable, scanned images.** ECR repositories refuse to overwrite a tag,
  scan every push for CVEs, and expire old images automatically. See
  [the module README](modules/ecr/README.md).
- **`default_tags`.** Every resource is tagged with project, environment and
  `ManagedBy` for cost allocation.

## CI

Every push and pull request runs `terraform fmt -check`, `terraform validate`,
`tflint` (AWS ruleset) and Checkov for each stack.

See the [roadmap](ROADMAP.md) for what's next.
