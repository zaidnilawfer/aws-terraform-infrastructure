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
