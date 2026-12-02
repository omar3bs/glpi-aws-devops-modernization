\# GLPI AWS DevOps Modernization



Modernizing GLPI using Docker, Terraform, and AWS cloud infrastructure.



\## Overview



This project modernizes a traditional GLPI IT Service Management deployment into a containerized AWS architecture.



The infrastructure is provisioned using reusable Terraform modules, with GLPI running on Amazon ECS Fargate.



\## Architecture



```mermaid

flowchart TD

&#x20;   U\[Users] --> ALB\[Application Load Balancer]

&#x20;   ALB --> ECS\[ECS Fargate]

&#x20;   ECS --> RDS\[(RDS MariaDB)]

&#x20;   ECS --> EFS\[(EFS Persistent Storage)]

&#x20;   ECS --> CW\[CloudWatch Logs]

&#x20;   ECS --> SM\[Secrets Manager]

&#x20;   ECR\[Amazon ECR] --> ECS
