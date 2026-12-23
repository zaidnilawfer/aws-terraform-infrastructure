output "vpc_id" {
  description = "Dev VPC ID."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Dev public subnet IDs."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Dev private subnet IDs."
  value       = module.vpc.private_subnet_ids
}

output "flow_logs_log_group_name" {
  description = "CloudWatch log group with the dev VPC's rejected-traffic flow logs."
  value       = module.vpc.flow_logs_log_group_name
}

output "security_group_ids" {
  description = "Security group IDs for the ALB, app and database tiers."
  value = {
    alb = module.security_groups.alb_security_group_id
    app = module.security_groups.app_security_group_id
    db  = module.security_groups.db_security_group_id
  }
}

output "ecr_repository_urls" {
  description = "ECR URLs for the Ticketing images (docker push targets)."
  value       = module.ecr.repository_urls
}
