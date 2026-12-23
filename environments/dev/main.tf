locals {
  name = "${var.project}-${var.environment}"
}

module "vpc" {
  source = "../../modules/vpc"

  name       = local.name
  cidr_block = var.vpc_cidr
  az_count   = 2

  # Dev keeps costs down: no NAT gateway until private workloads need egress.
  enable_nat_gateway = false

  # Only rejected traffic, kept for a week: enough to debug security group
  # and NACL issues without paying to ingest every accepted packet.
  enable_flow_logs         = true
  flow_logs_traffic_type   = "REJECT"
  flow_logs_retention_days = 7
}

module "security_groups" {
  source = "../../modules/security-groups"

  name     = local.name
  vpc_id   = module.vpc.vpc_id
  app_port = 8080 # Ticketing API (Spring Boot)
  db_port  = 3306 # MySQL
}

module "ecr" {
  source = "../../modules/ecr"

  name_prefix  = local.name
  repositories = ["ticketing-server", "ticketing-client"]

  # Dev can be torn down with images still inside; prod keeps the default.
  force_delete       = true
  keep_tagged_images = 10
}
