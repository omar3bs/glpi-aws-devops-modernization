# GLPI on AWS — DevOps Modernization

![AWS](https://img.shields.io/badge/AWS-Cloud%20Infrastructure-orange?logo=amazonaws)
![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?logo=terraform)
![Docker](https://img.shields.io/badge/Container-Docker-2496ED?logo=docker)
![GLPI](https://img.shields.io/badge/Application-GLPI%2012.0.2-4A90E2)

**Modernizing a manually deployed GLPI environment into a containerized, infrastructure-as-code AWS architecture.**

This project demonstrates the migration of GLPI from a traditional virtual-machine deployment to an AWS architecture built with Docker, Amazon ECS Fargate, Terraform, Amazon RDS, Amazon EFS, and an Application Load Balancer.

The goal was to make application deployment more repeatable, improve infrastructure management, and apply cloud-native practices to a real application.

> **Project status:** The AWS deployment was successfully demonstrated. The deployed infrastructure was subsequently destroyed to avoid ongoing AWS costs. The source code, Terraform modules, and deployment evidence are retained in this repository.

---

## Table of Contents

- [Project Background](#project-background)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Infrastructure Components](#infrastructure-components)
- [Docker Implementation](#docker-implementation)
- [Terraform Structure](#terraform-structure)
- [Security and Reliability](#security-and-reliability)
- [Deployment Evidence](#deployment-evidence)
- [Engineering Challenges and Decisions](#engineering-challenges-and-decisions)
- [Scheduler Status](#scheduler-status)
- [Deployment and Cleanup](#deployment-and-cleanup)
- [Future Improvements](#future-improvements)

## Project Background

The original GLPI environment was deployed manually on a virtual machine. While functional, this approach involved multiple manual configuration steps and made rebuilding the environment less straightforward.

The modernization focused on:

1. Packaging GLPI into a custom Docker image.
2. Automating application initialization and database configuration.
3. Provisioning AWS infrastructure using reusable Terraform modules.
4. Running GLPI on Amazon ECS with AWS Fargate.
5. Separating application files and configuration into persistent EFS storage.
6. Using Amazon RDS for managed database hosting.
7. Applying secure database connectivity and AWS networking practices.

The result was a working GLPI deployment accessible through an Application Load Balancer.

## Architecture

```mermaid
flowchart TD
    U[Users / Internet] --> ALB[Application Load Balancer]
    ALB --> ECS[ECS Fargate - GLPI Web Container]
    ECS --> RDS[(Amazon RDS MariaDB)]
    ECS --> EFS1[(EFS - GLPI Files)]
    ECS --> EFS2[(EFS - GLPI Configuration)]
    ECR[Amazon ECR] --> ECS
    SM[AWS Secrets Manager] --> ECS
    ECS --> CW[Amazon CloudWatch Logs]
```

The deployed environment was hosted in AWS Europe (Stockholm), `eu-north-1`.

### Network design

- Public-facing Application Load Balancer.
- Private subnets for ECS workloads.
- Private database connectivity.
- Security groups controlling communication between the application, database, and load balancer.
- VPC endpoints for supported AWS service connectivity.

The ECS service ran without a public IP address.

## Technology Stack

| Category | Technology |
|---|---|
| Cloud provider | AWS |
| Infrastructure as Code | Terraform |
| Containerization | Docker |
| Container orchestration | Amazon ECS |
| Compute | AWS Fargate |
| Container registry | Amazon ECR |
| Database | Amazon RDS MariaDB |
| Persistent storage | Amazon EFS |
| Load balancing | Application Load Balancer |
| Secrets management | AWS Secrets Manager |
| Monitoring and logs | Amazon CloudWatch |
| Networking | VPC, subnets, security groups, VPC endpoints |
| Application | GLPI 12.0.2 |
| Container runtime | PHP 8.5 / Apache |

## Infrastructure Components

### Amazon ECS and Fargate

GLPI was deployed as a containerized application using ECS Fargate.

The ECS service used:

- A dedicated ECS cluster.
- An ECS task definition.
- Private subnet placement.
- Security groups.
- Application Load Balancer integration.
- CloudWatch log configuration.
- Secrets Manager integration for database credentials.

### Amazon RDS

MariaDB was deployed using Amazon RDS rather than running the database inside the application container.

Database credentials were retrieved through AWS Secrets Manager. The application used TLS-protected database connections with certificate verification.

### Amazon EFS

EFS provided persistent storage outside the container lifecycle.

Two separate EFS access points were configured:

- GLPI application files.
- GLPI configuration.

This allowed application data and configuration to persist independently of the ECS container.

### Amazon ECR

A custom GLPI image was stored in Amazon ECR and referenced by the ECS task definition.

### Application Load Balancer

The ALB provided the public entry point to the application and forwarded traffic to the ECS service on port 8080.

## Docker Implementation

A custom Docker image was created using the PHP Apache base image.

The Docker implementation includes:

- GLPI 12.0.2 installation from the official release archive.
- SHA-256 verification of the downloaded GLPI archive.
- Required PHP extensions.
- Custom Apache configuration.
- PHP configuration.
- AWS RDS CA certificate.
- Custom container entrypoint.
- Scheduler script.
- Application health-check script.

### Automated initialization

The custom entrypoint handles application startup.

Its responsibilities include:

1. Validating required database environment variables.
2. Checking the availability of the RDS CA certificate.
3. Waiting for a successful database connection.
4. Verifying the database installation state.
5. Performing an initial GLPI installation when enabled.
6. Preserving existing installations.
7. Securing GLPI configuration files.
8. Starting the requested container process.

The initialization logic also refuses to overwrite inconsistent installation states.

### Container health checks

A custom health-check script verifies:

- HTTP availability.
- Required GLPI configuration files.
- Database connectivity.
- Successful database query execution.

The script is included in the image. The current ECS task definition does not configure it as an ECS container health check.

## Terraform Structure

The infrastructure was organized into reusable Terraform modules.

```text
terraform/
├── bootstrap/
├── environments/
│   ├── dev/
│   └── prod/
└── modules/
    ├── alb/
    ├── database/
    ├── ecr/
    ├── ecs/
    ├── efs/
    ├── networking/
    ├── security/
    └── vpc-endpoints/
```

### Module responsibilities

| Module | Responsibility |
|---|---|
| networking | VPC, subnets, and networking resources |
| security | Security groups and access control |
| ecr | Container image repository |
| database | RDS MariaDB |
| efs | Persistent file and configuration storage |
| alb | Application Load Balancer and target group |
| ecs | ECS cluster, task definition, and service |
| vpc-endpoints | Private connectivity to supported AWS services |

The development environment consumes these modules to create the application infrastructure.

The Terraform configuration includes an S3 backend design with state encryption and S3-native state locking.

> **Backend note:** The remote state bucket was deleted during the final AWS cleanup. The repository retains the infrastructure code, but the original remote backend must be provisioned again before using that configuration.

## Security and Reliability

### Database security

- Database credentials supplied through AWS Secrets Manager.
- TLS-enabled MySQL connections.
- RDS CA certificate included in the custom image.
- Server certificate verification enabled in the application connection logic.

### AWS security

- ECS tasks deployed in private subnets.
- No public IP assigned to ECS tasks.
- Security groups controlling application and database communication.
- IAM execution role with permission to retrieve the required database secret.
- EFS transit encryption enabled.

### Container security and reliability

- GLPI archive checksum verification.
- Non-root container execution using `www-data`.
- Configuration file permission hardening.
- Database readiness checks before application startup.
- Persistent storage separated from the container filesystem.

## Deployment Evidence

The following screenshots were captured during the successful AWS deployment.

### GLPI application

The application dashboard was accessible through the Application Load Balancer.

![GLPI Dashboard](docs/evidence/glpi-dashboard.png)

### ECS service health

The ECS service successfully ran its Fargate tasks.

![ECS Service Health](docs/evidence/ecs-service-health.png)

### Application Load Balancer

The ALB target group showed healthy application targets.

![ALB Target Health](docs/evidence/alb-target-health.png)

### RDS database

The managed database instance was provisioned and available.

![RDS Database](docs/evidence/rds-database.png)

## Engineering Challenges and Decisions

### Moving from manual deployment to containers

**Challenge:** A manually configured GLPI environment is difficult to reproduce consistently.

**Approach:** Created a custom Docker image and automated the initialization process through an entrypoint script.

### Database readiness and initialization

**Challenge:** The application must not start its installation process before the database is ready.

**Approach:** Added database connection retries and explicit checks for existing installation state.

### Secure database connectivity

**Challenge:** Database communication needed to use TLS with certificate verification.

**Approach:** Included the RDS CA bundle and configured the PHP MySQL connection logic to verify the server certificate.

### Persistent application data

**Challenge:** Container filesystems are not suitable as the only storage location for application data that must survive container replacement.

**Approach:** Used separate EFS access points for GLPI files and configuration.

### Managing infrastructure cost

**Challenge:** Keeping a complete ECS, RDS, EFS, and networking environment running can generate ongoing AWS costs.

**Approach:** After capturing deployment evidence and verifying the project, the deployed infrastructure was destroyed. The repository and screenshots were retained for demonstration and future deployment.

## Scheduler Status

A custom GLPI scheduler script is included in the Docker image.

The script executes GLPI automatic actions using:

```bash
php front/cron.php
```

The Docker entrypoint supports a scheduler container role when launched with the scheduler script as its command.

**Current implementation status:** The scheduler script is included and prepared, but the Terraform ECS module currently provisions only the GLPI web service. A separate ECS scheduler task or service has not yet been deployed.

## Deployment and Cleanup

The project was successfully deployed to AWS in the `eu-north-1` region.

The deployed environment was subsequently removed to avoid ongoing infrastructure costs.

The cleanup included the Terraform-managed application infrastructure, the ECR repository, and the remote Terraform state bucket and its stored versions.

The GitHub repository, source code, Terraform modules, and deployment screenshots were preserved.

The project can therefore be reviewed without maintaining an active AWS environment.

## Future Improvements

Potential next steps include:

- Deploying the GLPI scheduler as a separate ECS service or scheduled task.
- Integrating the custom container health check into the ECS task definition.
- Adding GitHub Actions for automated Terraform validation and Docker image builds.
- Adding image vulnerability scanning.
- Implementing a controlled deployment workflow for development and production.
- Adding automated infrastructure tests.
- Improving deployment documentation and operational runbooks.

## Repository

**GitHub:** [omar3bs/glpi-aws-devops-modernization](https://github.com/omar3bs/glpi-aws-devops-modernization)

The repository contains the Docker implementation, Terraform modules, environment configuration, scripts, and deployment evidence.

**Key takeaway:** This project demonstrates practical experience modernizing an application deployment using Docker, Terraform, AWS networking, ECS Fargate, managed database services, persistent storage, secrets management, and infrastructure lifecycle management.
