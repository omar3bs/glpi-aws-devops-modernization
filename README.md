# 

# \# GLPI AWS DevOps Modernization

# 

# A containerized deployment of \*\*GLPI 12.0.2 on AWS\*\*, built with Docker, Terraform, and Amazon ECS Fargate.

# 

# This project demonstrates the modernization of a traditional IT Service Management (ITSM) application into a cloud-hosted architecture using infrastructure as code, containerization, managed database services, persistent storage, and private networking.

# 

# \*\*Project status:\*\* Successfully deployed and tested. AWS infrastructure has since been destroyed to avoid ongoing costs. The source code, Terraform configuration, documentation, and deployment evidence remain available in this repository.

# 

# \---

# 

# \## Architecture

# 

# The application was deployed as a custom Docker container running on Amazon ECS Fargate.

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

# \### Architecture components

# 

# | Component | Purpose |

# |---|---|

# | Amazon ECS Fargate | Runs the GLPI application container |

# | Amazon ECR | Stores the custom Docker image |

# | Application Load Balancer | Provides application access |

# | Amazon RDS MariaDB | Stores application database data |

# | Amazon EFS | Provides persistent application storage |

# | AWS Secrets Manager | Stores database credentials |

# | Amazon CloudWatch | Collects application logs |

# | VPC Endpoints | Enables private connectivity to supported AWS services |

# | Terraform | Provisions and manages infrastructure |

# 

# \## Implemented Capabilities

# 

# \- Custom GLPI 12.0.2 Docker image.

# \- Amazon ECR image repository.

# \- Amazon ECS Fargate deployment.

# \- Application Load Balancer integration.

# \- Amazon RDS MariaDB database.

# \- Amazon EFS persistent storage.

# \- AWS Secrets Manager integration.

# \- CloudWatch application logging.

# \- Private subnets and VPC endpoints.

# \- Modular Terraform infrastructure.

# \- S3 remote Terraform state with native S3 state locking.

# 

# \## Technology Stack

# 

# | Category | Technology |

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

# | Secrets management | AWS Secrets Manager |

# | Logging | Amazon CloudWatch Logs |

# | Infrastructure as Code | Terraform |

# | Cloud provider | AWS |

# 

# \## AWS Network Design

# 

# The deployed architecture used a VPC with public and private subnets.

# 

# \- Public subnets hosted the Application Load Balancer.

# \- Private subnets hosted ECS tasks and the database.

# \- Security groups controlled communication between application components.

# \- VPC endpoints provided private connectivity to supported AWS services.

# \- No NAT Gateway was used in the deployed architecture.

# 

# \## Terraform Infrastructure

# 

# The Terraform configuration is organized into eight reusable modules.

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

# \### Environment configuration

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

# \### Terraform state bootstrap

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

# \*\*Cleanup note:\*\* The original remote state bucket and its associated resources were deleted during final AWS cleanup. A new backend must be provisioned before reusing the remote-state configuration.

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

# See \[Container Design](docs/container-design.md) for additional implementation details.

# 

# \## Persistent Data

# 

# Amazon EFS provided persistent storage for:

# 

# | GLPI directory | Purpose |

# |---|---|

# | `/var/www/glpi/config` | Application configuration |

# | `/var/www/glpi/files` | Application files and data |

# 

# The database was hosted separately on Amazon RDS MariaDB.

# 

# EFS access points provided the application with the required storage paths.

# 

# \## Security

# 

# Security considerations implemented in this project included:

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

# Terraform configuration is maintained in this repository. Execution plans should always be reviewed before applying infrastructure changes.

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

# \- Custom Docker image and container configuration.

# \- Reusable Terraform infrastructure modules.

# \- AWS development environment deployment.

# \- ECR image publishing.

# \- ECS Fargate application deployment.

# \- RDS, EFS, ALB, and VPC endpoint integration.

# \- Deployment testing and evidence collection.

# 

# \### Not implemented

# 

# \- Automated GitHub Actions CI/CD workflows.

# \- A separate ECS scheduler service.

# \- A production environment deployment.

# 

# The repository includes a production environment directory, but a production deployment has not been completed.

# 

# \## Deployment Evidence

# 

# The following screenshots document the successful AWS deployment before infrastructure cleanup.

# 

# \### GLPI Application Dashboard

# 

# !\[GLPI Dashboard](docs/evidence/glpi-dashboard.png)

# 

# \### ECS Service Health

# 

# !\[ECS Service Health](docs/evidence/ecs-service-health.png)

# 

# \### Application Load Balancer Target Health

# 

# !\[ALB Target Health](docs/evidence/alb-target-health.png)

# 

# \### RDS Database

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

# \## AWS Cleanup

# 

# After capturing deployment evidence and validating the application, the project infrastructure was destroyed.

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

# AWS resource checks were performed across all 17 enabled regions. No remaining GLPI project resources were found in the audited resource categories.

# 

# The separate resume website resources were preserved.

# 

# \*\*Current status:\*\* No GLPI AWS infrastructure is currently deployed. The Terraform configuration, Docker files, deployment documentation, and evidence remain in GitHub.

# 

# \## Project Purpose

# 

# This project demonstrates practical experience with:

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

# \*\*Repository:\*\* \[omar3bs/glpi-aws-devops-modernization](https://github.com/omar3bs/glpi-aws-devops-modernization)  

# \*\*Original AWS Region:\*\* `eu-north-1`



