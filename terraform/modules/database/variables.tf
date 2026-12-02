variable "project_name" {
  description = "Name of the GLPI project"
  type        = string
  default     = "glpi-modernization"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the RDS subnet group"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group ID for RDS MariaDB"
  type        = string
}

variable "instance_class" {
  description = "RDS database instance class"
  type        = string
  default     = "db.t4g.micro"
}

variable "db_name" {
  description = "Initial GLPI database name"
  type        = string
  default     = "glpi"
}

variable "db_username" {
  description = "MariaDB master username"
  type        = string
  default     = "glpi_admin"
}

variable "allocated_storage" {
  description = "Initial database storage in GiB"
  type        = number
  default     = 20
}
