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

variable "vpc_id" {
  description = "VPC ID where security groups will be created"
  type        = string
}

variable "app_port" {
  description = "Port exposed by the GLPI Docker container"
  type        = number
  default     = 8080
}
