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
}
