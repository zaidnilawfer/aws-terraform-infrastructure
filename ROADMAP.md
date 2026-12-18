# Roadmap

## Networking
- [x] Remote state backend (S3 + DynamoDB)
- [x] Multi-AZ VPC module with optional NAT
- [x] VPC flow logs to CloudWatch (module toggle)
- [x] Security groups module (ALB, app, database tiers)

## Compute & containers
- [ ] ECR repositories with lifecycle policy and scan on push
- [ ] ECS Fargate cluster + service module (task definition, autoscaling)
- [ ] Application Load Balancer with HTTPS listener (ACM) and health checks

## Data
- [ ] RDS MySQL module (private subnets, encrypted, automated backups, parameter group)
- [ ] Secrets Manager for DB credentials, injected into ECS tasks

## Edge & static hosting
- [ ] S3 + CloudFront module with OAC for the Angular frontend
- [ ] Route 53 records and ACM certificate validation

## Security & operations
- [ ] IAM OIDC provider + role for GitHub Actions (no long-lived keys)
- [ ] CloudWatch alarms and SNS topic for alerts
- [ ] AWS Budgets alert
- [ ] Prod environment with NAT per AZ and stricter settings

## Quality
- [x] fmt / validate / tflint / Checkov CI
- [ ] terraform-docs generated module READMEs
- [ ] Terratest or `terraform test` for the VPC module
- [ ] Plan-on-PR workflow posting the plan as a comment
