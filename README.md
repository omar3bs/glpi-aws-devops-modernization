# 

# \# GLPI AWS DevOps Modernization

# 

# A containerized deployment of GLPI 12.0.2 on AWS using Docker, Terraform, Amazon ECS Fargate, and managed AWS services.

# 

# This project demonstrates how a traditional GLPI IT Service Management application can be modernized into a modular, cloud-hosted architecture with persistent storage, private networking, and infrastructure as code.

# 

# \## Project Overview

# 

# The application runs as a custom Docker container deployed through Amazon ECS Fargate.

# 

# Terraform provisions the AWS infrastructure using reusable modules. Application data is stored on Amazon EFS, the database runs on Amazon RDS MariaDB, and container images are stored in Amazon ECR.

# 

# \## Implemented Capabilities

# 

# \- Custom GLPI Docker image.

# \- Amazon ECR image repository.

# \- Amazon ECS Fargate deployment.

# \- Application Load Balancer for application access.

# \- Amazon RDS MariaDB database.

# \- Amazon EFS persistent application storage.

# \- AWS Secrets Manager integration for database credentials.

# \- CloudWatch application logging.

# \- Private subnets and VPC endpoints.

# \- Modular Terraform infrastructure.

# \- S3 remote Terraform state with native state locking.

# 

# \## Architecture

# 

# ```mermaid

# flowchart TD

# &#x20;   U\[Users] --> ALB\[Application Load Balancer]

# 

# &#x20;   subgraph AWS\["AWS - eu-north-1"]

# &#x20;       ALB --> ECS\[ECS Fargate Service]

# &#x20;       ECR\[Amazon ECR] --> ECS

# 

# &#x20;       ECS --> RDS\[(RDS MariaDB)]

# &#x20;       ECS --> EFS\[(Amazon EFS)]

# &#x20;       ECS --> CW\[CloudWatch Logs]

# &#x20;       ECS --> SM\[Secrets Manager]

# 

# &#x20;       ECS --> VPCE\[VPC Endpoints]

# &#x20;       VPCE --> ECR

# &#x20;       VPCE --> SM

# &#x20;       VPCE --> CW

# &#x20;       VPCE --> S3\[S3 Gateway Endpoint]

# &#x20;   end

# ```

# 

# \## Network Design

# 

# \- Public subnets host the Application Load Balancer.

# \- Private subnets host ECS tasks and the database.

# \- Security groups control communication between application components.

# \- VPC endpoints provide private connectivity to supported AWS services.

# \- No NAT Gateway was used in the deployed architecture.

# 

# \## Technology Stack

# 

# | Component | Technology |

# |---|---|

# | ITSM application | GLPI 12.0.2 |

# | Containerization | Docker |

# | Container registry | Amazon ECR |

# | Container orchestration | Amazon ECS Fargate |

# | Web server | Apache |

# | Runtime | PHP 8.5.13 |

# | Database | Amazon RDS MariaDB 11.8 series |

# | Persistent storage | Amazon EFS |

# | Load balancing | Application Load Balancer |

# | Secrets | AWS Secrets Manager |

# | Logging | Amazon CloudWatch Logs |

# | Infrastructure as Code | Terraform |

# | Cloud provider | AWS |

# 

# \## Terraform Infrastructure

# 

# The infrastructure is organized into eight reusable modules.

# 

# | Module | Responsibility |

# |---|---|

# | networking | VPC, subnets, and routing |

# | security | Security groups and access controls |

# | alb | Application Load Balancer and target group |

# | database | RDS MariaDB |

# | efs | Persistent storage and access points |

# | ecr | Container image repository |

# | ecs | ECS cluster, task definition, and service |

# | vpc-endpoints | Private AWS service connectivity |

# 

# \### Environment Configuration

# 

# The development environment is located in:

# 

# `terraform/environments/dev/`

# 

# The original remote state configuration used:

# 

# \- Backend: Amazon S3

# \- State key: `glpi/dev/terraform.tfstate`

# \- State encryption: Enabled

# \- State locking: Native S3 lockfile

# \- AWS provider: HashiCorp AWS provider 6.x

# 

# \### Terraform State Bootstrap

# 

# The bootstrap configuration is located in:

# 

# `terraform/bootstrap/`

# 

# It provisions the S3 bucket originally used for remote Terraform state.

# 

# The original bucket configuration included:

# 

# \- Versioning enabled.

# \- AES-256 server-side encryption.

# \- S3 public access blocked.

# \- Terraform `prevent\_destroy` protection.

# 

# \*\*Note:\*\* The original remote state bucket and its associated resources were deleted during final AWS cleanup. A new backend must be provisioned before reusing the remote-state configuration.

# 

# \## Container Design

# 

# The custom image is built from `php:8.5.13-apache-trixie`, pinned by image digest.

# 

# The Dockerfile:

# 

# \- Downloads the official GLPI 12.0.2 release.

# \- Verifies the release archive using SHA-256.

# \- Installs the required PHP extensions.

# \- Configures Apache to listen on port 8080.

# \- Configures PHP for GLPI.

# \- Includes custom entrypoint, cron, and health-check scripts.

# \- Runs the application as the non-root `www-data` user.

# \- Enables database TLS certificate verification.

# 

# The deployed ECS task used image tag `0.3.4`.

# 

# See \[Container Design](docs/container-design.md) for further details.

# 

# \## Persistent Data

# 

# Amazon EFS provided persistent storage for:

# 

# \- GLPI configuration: `/var/www/glpi/config`

# \- GLPI files: `/var/www/glpi/files`

# 

# The database was hosted separately on Amazon RDS MariaDB.

# 

# EFS access points provided the application with the required storage paths.

# 

# \## Security

# 

# Security considerations implemented in this project include:

# 

# \- Private application and database subnets.

# \- Security-group-based network access.

# \- Database credentials retrieved from AWS Secrets Manager.

# \- TLS certificate verification for database connections.

# \- Encrypted EFS and RDS storage.

# \- Non-root container execution.

# \- SHA-256 verification of the downloaded GLPI release.

# \- Pinned Docker base image digest.

# \- Restricted public access to the Terraform state bucket.

# \- Encrypted and versioned remote Terraform state.

# 

# \## Deployment Workflow

# 

# The project followed this deployment workflow:

# 

# 1\. Build the custom GLPI Docker image.

# 2\. Authenticate to Amazon ECR.

# 3\. Push the image to the ECR repository.

# 4\. Initialize the Terraform development environment.

# 5\. Review the Terraform execution plan.

# 6\. Provision or update the AWS infrastructure.

# 7\. Deploy the ECS task using the selected image tag.

# 8\. Access GLPI through the Application Load Balancer.

# 

# Terraform configuration is maintained in the repository. Review all plans before applying infrastructure changes.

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

# \## Current Implementation Scope

# 

# \### Implemented

# 

# \- Docker image and container configuration.

# \- Terraform infrastructure modules.

# \- AWS development deployment.

# \- ECR image publishing.

# \- ECS Fargate application deployment.

# \- RDS, EFS, ALB, and VPC endpoint integration.

# 

# \### Not Implemented

# 

# \- Automated GitHub Actions CI/CD workflows.

# \- A separate ECS scheduler service.

# \- A production environment deployment.

# 

# The repository includes a production environment directory, but this does not mean a production deployment has been completed.

# 

# \## Project Evidence

# 

# The following screenshots document the successful AWS deployment before infrastructure cleanup.

# 

# \### 1. GLPI Application Dashboard

# 

# !\[GLPI Dashboard](docs/evidence/glpi-dashboard.png)

# 

# \### 2. AWS ECS Service Health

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

# \## Cost Considerations

# 

# The deployed architecture used managed AWS services, some of which incur charges while provisioned.

# 

# Potential cost-generating resources included:

# 

# \- Application Load Balancer.

# \- Amazon RDS.

# \- Amazon EFS.

# \- ECS Fargate.

# \- VPC interface endpoints.

# \- CloudWatch Logs.

# \- ECR image storage.

# 

# The development environment was destroyed after the demonstration to avoid ongoing infrastructure costs.

# 

# The remote Terraform state bucket was also deleted during final cleanup. The Terraform configuration remains available as a reusable blueprint.

# 

# \## Cleanup

# 

# The AWS development environment was successfully deployed and tested.

# 

# After capturing deployment evidence, all project AWS infrastructure was destroyed to avoid ongoing infrastructure costs.

# 

# The cleanup included:

# 

# \- ECS Fargate resources.

# \- Application Load Balancer.

# \- RDS database.

# \- EFS file system.

# \- ECR repository.

# \- VPC networking and endpoints.

# \- CloudWatch log group.

# \- Terraform remote state bucket and its stored versions.

# 

# AWS resource checks were performed across all 17 enabled regions.

# 

# No remaining GLPI project resources were found in the audited resource categories.

# 

# The resume website resources were preserved.

# 

# \*\*Current status:\*\* No GLPI AWS infrastructure is currently deployed. The Terraform configuration and deployment documentation remain in GitHub.

# 

# \## Project Purpose

# 

# This project demonstrates practical skills in:

# 

# \- AWS infrastructure design.

# \- Terraform modules and remote state management.

# \- Docker image development.

# \- ECS Fargate deployments.

# \- AWS networking and security.

# \- Managed databases and persistent storage.

# \- Cloud troubleshooting and deployment operations.

# 

# \---

# 

# \*\*Project:\*\* GLPI AWS DevOps Modernization  

# \*\*Repository:\*\* https://github.com/omar3bs/glpi-aws-devops-modernization  

# \*\*Original AWS Region:\*\* eu-north-1



