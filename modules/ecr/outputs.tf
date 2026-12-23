output "repository_urls" {
  description = "Map of short repository name to its full URL, for docker push and task definitions."
  value       = { for k, r in aws_ecr_repository.this : k => r.repository_url }
}

output "repository_arns" {
  description = "Map of short repository name to its ARN, for IAM policies (e.g. CI push permissions)."
  value       = { for k, r in aws_ecr_repository.this : k => r.arn }
}
