# 

# <p align="center">

# &#x20; <h1 align="center">GLPI AWS DevOps Modernization</h1>

# &#x20; <p align="center">

# &#x20;   Modernizing a traditional ITSM application into a containerized AWS deployment using Docker, Terraform, and Amazon ECS Fargate.

# &#x20; </p>

# &#x20; <p align="center">

# &#x20;   <img src="https://img.shields.io/badge/AWS-Cloud-orange?logo=amazonaws" alt="AWS">

# &#x20;   <img src="https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform" alt="Terraform">

# &#x20;   <img src="https://img.shields.io/badge/Docker-Containers-2496ED?logo=docker" alt="Docker">

# &#x20;   <img src="https://img.shields.io/badge/GLPI-12.0.2-2C8EBB" alt="GLPI">

# &#x20;   <img src="https://img.shields.io/badge/Amazon-ECS%20Fargate-FF9900?logo=amazonaws" alt="ECS">

# &#x20; </p>

# </p>

# 

# <p align="center">

# &#x20; <img src="docs/evidence/glpi-dashboard.png" alt="GLPI Application Dashboard" width="850">

# </p>

# 

# \---

# 

# \## Table of Contents

# 

# \- \[Overview](#overview)

# \- \[Project Objectives](#project-objectives)

# \- \[Traditional Deployment vs. AWS Modernization](#traditional-deployment-vs-aws-modernization)

# \- \[Architecture](#architecture)

# \- \[Technology Stack](#technology-stack)

# \- \[Infrastructure as Code](#infrastructure-as-code)

# \- \[Container Engineering](#container-engineering)

# \- \[Networking and Security](#networking-and-security)

# \- \[Persistent Storage](#persistent-storage)

# \- \[Deployment Workflow](#deployment-workflow)

# \- \[Deployment Evidence](#deployment-evidence)

# \- \[Implementation Scope](#implementation-scope)

# \- \[Cost Management and Cleanup](#cost-management-and-cleanup)

# \- \[Repository Structure](#repository-structure)

# \- \[Skills Demonstrated](#skills-demonstrated)

# 

# \---

# 

# \## Overview

# 

# This project demonstrates the modernization of \*\*GLPI 12.0.2\*\*, an open-source IT Service Management (ITSM) platform, by migrating its deployment into a containerized AWS architecture.

# 

# The application was packaged into a custom Docker image and deployed using Amazon ECS Fargate. Terraform was used to provision the supporting cloud infrastructure through reusable modules.

# 

# The architecture integrates managed AWS services for database hosting, persistent storage, container image management, secrets management, and application logging.

# 

# The deployment was successfully tested before the AWS infrastructure was destroyed to avoid ongoing costs.

# 

# \### Project Highlights

# 

# \- Custom GLPI Docker image.

# \- Infrastructure provisioned using modular Terraform.

# \- Amazon ECS Fargate application deployment.

# \- Amazon ECR container image repository.

# \- Application Load Balancer.

# \- Amazon RDS MariaDB.

# \- Amazon EFS persistent storage.

# \- AWS Secrets Manager integration.

# \- CloudWatch logging.

# \- Private subnets and VPC endpoints.

# \- Deployment evidence captured from the running AWS environment.

# 

# \## Project Objectives

# 

# The main objectives were to:

# 

# 1\. Containerize an existing GLPI application.

# 2\. Design a modular and reusable Terraform infrastructure.

# 3\. Deploy the application using Amazon ECS Fargate.

# 4\. Separate application, database, and persistent storage components.

# 5\. Implement private networking and security controls.

# 6\. Use managed AWS services to reduce infrastructure administration.

# 7\. Document the deployment and preserve the infrastructure as a reusable blueprint.

# 

# \## Traditional Deployment vs. AWS Modernization

# 

# | Area | Traditional Deployment | Modernized Architecture |

# |---|---|---|

# | Application | Manually installed GLPI | Custom Docker container |

# | Infrastructure | Manually configured server | Terraform-managed AWS resources |

# | Application hosting | Individual server | Amazon ECS Fargate |

# | Database | Locally managed database | Amazon RDS MariaDB |

# | Storage | Local filesystem | Amazon EFS |

# | Container images | Not applicable | Amazon ECR |

# | Application access | Server-based access | Application Load Balancer |

# | Credentials | Local configuration | AWS Secrets Manager |

# | Logging | Server logs | CloudWatch Logs |

# 

# \## Architecture

# 

# The deployed architecture was hosted in AWS Europe (Stockholm), `eu-north-1`.

# 

# \### Architecture Diagram

# 

# ```mermaid

# flowchart TD

# &#x20;   U\[Users] --> ALB\[Application Load Balancer]

# 

# &#x20;   subgraph AWS\["AWS - eu-north-1"]

# &#x20;       subgraph Public\["Public Subnets"]

# &#x20;           ALB

# &#x20;       end

# 

# &#x20;       subgraph Private\["Private Subnets"]

# &#x20;           ECS\[ECS Fargate Service]

# &#x20;           RDS\[(RDS MariaDB)]

# &#x20;           EFS\[(Amazon EFS)]

# &#x20;       end

# 

# &#x20;       ECR\[Amazon ECR] --> ECS

# &#x20;       ALB --> ECS

# 

# &#x20;       ECS --> RDS

# &#x20;       ECS --> EFS

# &#x20;       ECS --> CW\[CloudWatch Logs]

# &#x20;       ECS --> SM\[Secrets Manager]

# 

# &#x20;       ECS --> VPCE\[VPC Endpoints]

# &#x20;       VPCE --> S3\[S3 Gateway Endpoint]

# &#x20;   end

# ```

# 

# \### Architecture Components

# 

# | Component | Responsibility |

# |---|---|

# | Application Load Balancer | Application traffic distribution |

# | ECS Fargate | Runs the GLPI application container |

# | Amazon ECR | Stores the custom container image |

# | Amazon RDS MariaDB | Application database |

# | Amazon EFS | Persistent application storage |

# | Secrets Manager | Database credential management |

# | CloudWatch Logs | Application logging |

# | VPC Endpoints | Private connectivity to supported AWS services |

# 

# \## Technology Stack

# 

# | Category | Technology |

# |---|---|

# | ITSM Application | GLPI 12.0.2 |

# | Containerization | Docker |

# | Container Registry | Amazon ECR |

# | Container Orchestration | Amazon ECS Fargate |

# | Web Server | Apache |

# | Runtime | PHP 8.5.13 |

# | Database | Amazon RDS MariaDB 11.8 series |

# | Persistent Storage | Amazon EFS |

# | Load Balancing | Application Load Balancer |

# | Secrets Management | AWS Secrets Manager |

# | Logging | Amazon CloudWatch |

# | Infrastructure as Code | Terraform |

# | Cloud Provider | AWS |

# 

# \## Infrastructure as Code

# 

# Terraform was used to provision the AWS environment through reusable modules.

# 

# \### Terraform Modules

# 

# | Module | Responsibility |

# |---|---|

# | `networking` | VPC, subnets, and routing |

# | `security` | Security groups and access controls |

# | `alb` | Application Load Balancer and target group |

# | `database` | RDS MariaDB |

# | `efs` | Persistent storage and access points |

# | `ecr` | Container image repository |

# | `ecs` | ECS cluster, task definition, and service |

# | `vpc-endpoints` | Private AWS service connectivity |

# 

# \### Environment Structure

# 

# The development environment is located in:

# 

# `terraform/environments/dev/`

# 

# The repository also contains a production environment directory, but a production deployment was not completed.

# 

# \### Remote Terraform State

# 

# The original Terraform configuration used an Amazon S3 backend.

# 

# \- State key: `glpi/dev/terraform.tfstate`

# \- Encryption: Enabled

# \- Versioning: Enabled

# \- State locking: Native S3 lockfile

# \- Bootstrap configuration: `terraform/bootstrap/`

# 

# \*\*Cleanup note:\*\* The original state bucket and its stored versions were deleted during final AWS cleanup. A new backend must be provisioned before reusing the remote-state configuration.

# 

# \## Container Engineering

# 

# A custom Docker image was developed for GLPI 12.0.2.

# 

# The image was based on:

# 

# `php:8.5.13-apache-trixie`

# 

# \### Docker Implementation

# 

# The Dockerfile and supporting scripts implement:

# 

# \- Official GLPI release download.

# \- SHA-256 release archive verification.

# \- Required PHP extension installation.

# \- Apache configuration on port 8080.

# \- PHP configuration for GLPI.

# \- Custom entrypoint script.

# \- Cron integration.

# \- Health-check script.

# \- Non-root execution using `www-data`.

# \- Database TLS certificate verification.

# \- Base image pinned by digest.

# 

# The deployed ECS task used image tag `0.3.4`.

# 

# Additional details are available in \[Container Design](docs/container-design.md).

# 

# \## Networking and Security

# 

# The architecture used public and private subnets.

# 

# \### Networking

# 

# \- Public subnets hosted the Application Load Balancer.

# \- Private subnets hosted ECS tasks and the database.

# \- Security groups restricted communication between components.

# \- VPC endpoints provided private connectivity to supported AWS services.

# \- No NAT Gateway was used.

# 

# \### Security Measures

# 

# \- Private application and database subnets.

# \- Security-group-based network restrictions.

# \- Database credentials retrieved through Secrets Manager.

# \- TLS certificate verification for database connections.

# \- Encrypted RDS and EFS storage.

# \- Non-root container execution.

# \- SHA-256 verification of the GLPI release.

# \- Pinned Docker base image digest.

# \- Restricted public access to the Terraform state bucket.

# \- Encrypted and versioned Terraform remote state.

# 

# \## Persistent Storage

# 

# Amazon EFS was used to provide persistent application storage independently of the ECS container lifecycle.

# 

# | Application Path | Purpose |

# |---|---|

# | `/var/www/glpi/config` | GLPI configuration |

# | `/var/www/glpi/files` | GLPI application files |

# 

# Amazon RDS MariaDB hosted the application database separately.

# 

# EFS access points provided the required application storage paths.

# 

# \## Deployment Workflow

# 

# The original deployment followed these steps:

# 

# 1\. Build the custom GLPI Docker image.

# 2\. Authenticate to Amazon ECR.

# 3\. Push the image to the ECR repository.

# 4\. Initialize the Terraform development environment.

# 5\. Review the Terraform execution plan.

# 6\. Provision AWS infrastructure.

# 7\. Deploy the ECS task using the selected image tag.

# 8\. Access the application through the Application Load Balancer.

# 9\. Validate application and infrastructure health.

# 

# Terraform plans were reviewed before applying infrastructure changes.

# 

# \## Deployment Evidence

# 

# The following screenshots were captured during the successful AWS deployment, before infrastructure cleanup.

# 

# \### 1. GLPI Application Dashboard

# 

# !\[GLPI Dashboard](docs/evidence/glpi-dashboard.png)

# 

# \### 2. ECS Service Health

# 

# !\[ECS Service Health](docs/evidence/ecs-service-health.png)

# 

# \### 3. Application Load Balancer Target Health

# 

# !\[ALB Target Health](docs/evidence/alb-target-health.png)

# 

# \### 4. RDS Database

# 

# !\[RDS Database](docs/evidence/rds-database.png)

# 

# \## Implementation Scope

# 

# \### Implemented

# 

# \- Custom GLPI Docker image.

# \- Terraform infrastructure modules.

# \- AWS development environment deployment.

# \- ECR image publishing.

# \- ECS Fargate application deployment.

# \- RDS MariaDB integration.

# \- EFS persistent storage.

# \- Application Load Balancer integration.

# \- VPC endpoints.

# \- Secrets Manager integration.

# \- CloudWatch logging.

# \- Deployment validation and evidence collection.

# 

# \### Not Implemented

# 

# \- Automated GitHub Actions CI/CD workflows.

# \- A separate ECS scheduler service.

# \- Production environment deployment.

# 

# These distinctions are intentional: the repository documents the actual implementation rather than claiming unfinished capabilities.

# 

# \## Cost Management and Cleanup

# 

# The deployed architecture used several AWS services that can incur charges while provisioned, including:

# 

# \- ECS Fargate.

# \- Application Load Balancer.

# \- RDS.

# \- EFS.

# \- VPC interface endpoints.

# \- CloudWatch Logs.

# \- ECR image storage.

# 

# After successful deployment testing and evidence collection, the development infrastructure was destroyed to avoid ongoing costs.

# 

# The cleanup included:

# 

# \- ECS resources.

# \- Application Load Balancer.

# \- RDS database.

# \- EFS filesystem.

# \- ECR repository.

# \- VPC networking and endpoints.

# \- CloudWatch log group.

# \- Terraform remote state bucket and stored versions.

# 

# AWS resource checks were performed across all 17 enabled regions. No remaining GLPI project resources were found in the audited resource categories.

# 

# The separate resume website resources were preserved.

# 

# \*\*Current status:\*\* No GLPI AWS infrastructure is currently deployed. The Terraform configuration and Docker implementation remain available as a reusable project blueprint.

# 

# \## Repository Structure

# 

# ```text

# .

# ├── .github/

# │   └── workflows/

# ├── docker/

# │   ├── apache/

# │   ├── certs/

# │   ├── php/

# │   ├── scripts/

# │   ├── Dockerfile

# │   └── compose.yaml

# ├── docs/

# │   ├── architecture/

# │   ├── evidence/

# │   │   ├── alb-target-health.png

# │   │   ├── ecs-service-health.png

# │   │   ├── glpi-dashboard.png

# │   │   └── rds-database.png

# │   └── container-design.md

# ├── legacy/

# ├── scripts/

# ├── terraform/

# │   ├── bootstrap/

# │   ├── environments/

# │   │   ├── dev/

# │   │   └── prod/

# │   └── modules/

# │       ├── alb/

# │       ├── database/

# │       ├── ecr/

# │       ├── ecs/

# │       ├── efs/

# │       ├── networking/

# │       ├── security/

# │       └── vpc-endpoints/

# └── README.md

# ```

# 

# \## Skills Demonstrated

# 

# This project demonstrates practical experience with:

# 

# \- AWS cloud infrastructure design.

# \- Terraform modules and infrastructure lifecycle management.

# \- Docker image development.

# \- Amazon ECS Fargate deployments.

# \- Amazon ECR container image management.

# \- AWS VPC networking and security.

# \- Managed databases and persistent storage.

# \- Secrets management.

# \- Cloud troubleshooting.

# \- Deployment validation and cost-conscious infrastructure cleanup.

# 

# \---

# 

# <p align="center">

# &#x20; <b>GLPI AWS DevOps Modernization</b>

# &#x20; <br>

# &#x20; Built with Docker, Terraform, and AWS.

# &#x20; <br><br>

# &#x20; <a href="https://github.com/omar3bs/glpi-aws-devops-modernization">View Repository</a>

# </p>



