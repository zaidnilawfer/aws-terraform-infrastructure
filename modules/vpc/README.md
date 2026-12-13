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
| `enable_flow_logs` | `false` | Send VPC flow logs to CloudWatch Logs |
| `flow_logs_traffic_type` | `ALL` | `ACCEPT`, `REJECT` or `ALL` |
| `flow_logs_retention_days` | `30` | Any CloudWatch retention value |
| `tags` | `{}` | Merged into every resource |

Outputs: `vpc_id`, `vpc_cidr_block`, `public_subnet_ids`,
`private_subnet_ids`, `availability_zones`, `nat_gateway_ids`,
`flow_logs_log_group_name`.

## Flow logs

When `enable_flow_logs = true` the module creates a CloudWatch log group
with retention, an IAM role that only VPC Flow Logs from this account can
assume (`aws:SourceAccount` condition), a least-privilege policy scoped to
that log group, and the flow log itself with 1-minute aggregation.

Query rejected traffic in CloudWatch Logs Insights:

```
fields @timestamp, srcAddr, dstAddr, dstPort, protocol
| filter action = "REJECT"
| stats count(*) as attempts by srcAddr, dstPort
| sort attempts desc
| limit 20
```
