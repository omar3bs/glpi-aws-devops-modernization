terraform {
  required_version = ">= 1.17.0"

  backend "s3" {
    bucket       = "glpi-modernization-tfstate-623244137261-eu-north-1"
    key          = "glpi/dev/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"

  default_tags {
    tags = {
      Project     = "GLPI-Modernization"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}
module "networking" {
  source = "../../modules/networking"

  project_name = "glpi-modernization"
  environment  = "dev"
}

output "vpc_id" {
  description = "ID of the GLPI development VPC"
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.networking.private_subnet_ids
}
module "ecr" {
  source = "../../modules/ecr"

  repository_name = "glpi-modernization"
}

output "ecr_repository_url" {
  description = "ECR repository URL for GLPI Docker images"
  value       = module.ecr.repository_url
}
module "security" {
  source = "../../modules/security"

  project_name = "glpi-modernization"
  environment  = "dev"
  vpc_id       = module.networking.vpc_id
}

output "alb_security_group_id" {
  value = module.security.alb_security_group_id
}

output "ecs_security_group_id" {
  value = module.security.ecs_security_group_id
}

output "rds_security_group_id" {
  value = module.security.rds_security_group_id
}

output "efs_security_group_id" {
  value = module.security.efs_security_group_id
}
module "database" {
  source = "../../modules/database"

  project_name          = "glpi-modernization"
  environment           = "dev"
  private_subnet_ids    = module.networking.private_subnet_ids
  rds_security_group_id = module.security.rds_security_group_id
}

output "db_endpoint" {
  description = "RDS MariaDB endpoint"
  value       = module.database.db_endpoint
}

output "db_secret_arn" {
  description = "RDS-managed database credentials secret ARN"
  value       = module.database.db_secret_arn
}

module "efs" {
  source = "../../modules/efs"

  project_name          = "glpi-modernization"
  environment           = "dev"
  private_subnet_ids    = module.networking.private_subnet_ids
  efs_security_group_id = module.security.efs_security_group_id
}

output "efs_file_system_id" {
  description = "EFS file system ID"
  value       = module.efs.file_system_id
}

output "efs_dns_name" {
  description = "EFS DNS name"
  value       = module.efs.file_system_dns_name
}
module "vpc_endpoints" {
  source = "../../modules/vpc-endpoints"

  project_name               = "glpi-modernization"
  environment                = "dev"
  aws_region                 = "eu-north-1"
  vpc_id                     = module.networking.vpc_id
  private_subnet_ids         = module.networking.private_subnet_ids
  private_route_table_ids    = module.networking.private_route_table_ids
  endpoint_security_group_id = module.security.vpc_endpoints_security_group_id
}

output "vpc_interface_endpoint_ids" {
  description = "Private interface VPC endpoint IDs"
  value       = module.vpc_endpoints.interface_endpoint_ids
}

output "vpc_s3_endpoint_id" {
  description = "S3 gateway endpoint ID"
  value       = module.vpc_endpoints.s3_endpoint_id
}
output "efs_access_point_id" {
  description = "EFS access point ID for GLPI"
  value       = module.efs.access_point_id
}

module "alb" {
  source = "../../modules/alb"

  project_name          = "glpi-modernization"
  environment           = "dev"
  alb_security_group_id = module.security.alb_security_group_id
  public_subnet_ids     = module.networking.public_subnet_ids
  vpc_id                = module.networking.vpc_id
}

output "alb_dns_name" {
  description = "Public DNS name of the GLPI Application Load Balancer"
  value       = module.alb.load_balancer_dns_name
}

output "alb_target_group_arn" {
  description = "GLPI ALB target group ARN"
  value       = module.alb.target_group_arn
}

output "efs_config_access_point_id" {
  description = "EFS access point ID for persistent GLPI configuration"
  value       = module.efs.config_access_point_id
}

module "ecs" {
  source = "../../modules/ecs"

  project_name = "glpi-modernization"
  environment  = "dev"
  aws_region   = "eu-north-1"

  vpc_id                = module.networking.vpc_id
  private_subnet_ids    = module.networking.private_subnet_ids
  ecs_security_group_id = module.security.ecs_security_group_id

  alb_target_group_arn = module.alb.target_group_arn
  ecr_repository_url   = module.ecr.repository_url
  image_tag            = "0.3.4"

  db_endpoint   = module.database.db_endpoint
  db_name       = "glpi"
  db_secret_arn = module.database.db_secret_arn

  efs_file_system_id         = module.efs.file_system_id
  efs_access_point_id        = module.efs.access_point_id
  efs_config_access_point_id = module.efs.config_access_point_id
}

output "ecs_cluster_name" {
  value = module.ecs.cluster_name
}

output "ecs_service_name" {
  value = module.ecs.service_name
}

output "ecs_task_definition_arn" {
  value = module.ecs.task_definition_arn
}

output "ecs_log_group_name" {
  value = module.ecs.log_group_name
}
