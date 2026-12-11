# VPC module

Multi-AZ VPC with public and private subnets, an internet gateway and
optional NAT gateway(s).

```hcl
module "vpc" {
  source = "../../modules/vpc"

  name               = "zn-dev"
  cidr_block         = "10.10.0.0/16"
  az_count           = 2
  enable_nat_gateway = false # turn on when private workloads need egress
}
```

| Input | Default | Notes |
| --- | --- | --- |
| `name` | – | Prefix for resource names |
| `cidr_block` | `10.0.0.0/16` | Split into /20 subnets |
| `az_count` | `2` | 1–4 |
| `enable_nat_gateway` | `false` | NAT gateways cost money, so they're off by default |
| `single_nat_gateway` | `true` | One shared NAT, or one per AZ for HA |
| `tags` | `{}` | Merged into every resource |

Outputs: `vpc_id`, `vpc_cidr_block`, `public_subnet_ids`,
`private_subnet_ids`, `availability_zones`, `nat_gateway_ids`.
