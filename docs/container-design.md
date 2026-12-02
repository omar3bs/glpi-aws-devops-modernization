# GLPI Container Design

## 1. Purpose

This document describes the GLPI container implementation used by the GLPI AWS DevOps Modernization project. It records the configuration present in the repository and the design used for the AWS development deployment.

## 2. Base Image and Application

| Component | Implementation |
|---|---|
| Base image | `php:8.5.13-apache-trixie` |
| Base image integrity | Pinned by SHA-256 image digest |
| Operating system | Debian Trixie |
| PHP | 8.5.13 |
| Web server | Apache |
| GLPI | 12.0.2 |
| Database engine | Amazon RDS for MariaDB, 11.8 series |
| Container HTTP port | `8080` |

The Dockerfile downloads the official GLPI release archive and verifies it against a configured SHA-256 checksum before extracting it into `/var/www/glpi`.

The image installs the PHP extensions required by this build, including `mysqli`, `pdo_mysql`, `gd`, `intl`, `zip`, `bcmath`, `bz2`, `exif`, and `ldap`.

## 3. Apache and Runtime Configuration

- Apache listens on port `8080`.
- The GLPI Apache virtual host configuration is copied into the image.
- Apache rewrite support is enabled.
- Project-specific PHP settings are copied from `docker/php/glpi.ini`.
- The container runs as the non-root `www-data` user.
- The image includes startup, scheduler, and health-check scripts.

The Docker build normalizes the shell scripts, checks that each uses the expected `/bin/sh` interpreter, applies executable permissions, and validates their syntax with `sh -n`.

## 4. Database Connectivity and TLS

The container receives database connection settings through environment variables. Required values include:

- `DB_HOST`
- `DB_NAME`
- `DB_USER`
- `DB_PASSWORD`

Optional settings include `DB_PORT`, `DB_SSL_CA`, and `GLPI_AUTO_INSTALL`.

The default database port is `3306`. The default CA certificate path is:

`/etc/ssl/certs/rds-ca-bundle.pem`

The RDS CA bundle is copied into the image. The entrypoint waits for the database connection and uses TLS with server-certificate verification. It retries the connection up to 30 times, sleeping five seconds between attempts, before exiting with an error.

The Dockerfile also applies certificate-verification settings to the GLPI database runtime and database installation/configuration code paths.

## 5. Initialization and Data Protection

Automatic installation is disabled by default. It must be explicitly enabled with:

`GLPI_AUTO_INSTALL=true`

The entrypoint checks the database tables, GLPI database configuration, and encryption-key file before deciding what to do.

- **Existing installation:** When the configuration file, encryption key, and database tables are present, the entrypoint preserves the existing installation.
- **Fresh installation:** When the database is empty and the configuration and key files do not exist, installation proceeds only if `GLPI_AUTO_INSTALL=true`.
- **Inconsistent state:** If the database and configuration files do not match either expected state, startup stops and refuses to overwrite data.

The entrypoint sets restrictive permissions on the database configuration and encryption-key files.

## 6. Persistent Data

The GLPI application uses persistent storage for application data that must survive container replacement.

| GLPI path | Purpose |
|---|---|
| `/var/www/glpi/config` | Application configuration and encryption key |
| `/var/www/glpi/files` | GLPI files and uploaded content |
| `/var/www/glpi/plugins` | Plugin files |
| `/var/www/glpi/marketplace` | Marketplace content |

For the AWS deployment, persistent GLPI data is provided through Amazon EFS. The database is hosted separately in Amazon RDS for MariaDB; it is not stored in the application container.

## 7. Container Scripts

| Script | Responsibility |
|---|---|
| `docker/scripts/entrypoint.sh` | Validates configuration, waits for the database, handles safe initialization, and starts the requested process |
| `docker/scripts/cron.sh` | Runs GLPI scheduled actions |
| `docker/scripts/healthcheck.sh` | Provides the container health-check command |

The entrypoint recognizes a scheduler role when the requested command is `glpi-cron.sh`. The image therefore contains scheduler support, but a separate ECS scheduler service is not part of the deployed AWS environment documented by this project.

## 8. Deployment

The project contains a custom Docker image intended for the following deployment paths:

- Local Docker Compose development and testing.
- Amazon ECR as the image registry.
- Amazon ECS Fargate as the AWS container runtime.

The documented AWS development deployment used image tag `0.3.4` in Amazon ECR and ran GLPI on ECS Fargate behind an Application Load Balancer.

## 9. Security Measures

- Base image is pinned to a specific digest.
- GLPI release archive is verified using SHA-256.
- The application process runs as the non-root `www-data` user.
- Database credentials are supplied at runtime rather than baked into the image.
- Database connections use TLS and verify the server certificate.
- The RDS CA bundle is included in the image.
- GLPI configuration and encryption-key files receive restrictive file permissions.
- Startup refuses to overwrite data when it detects an inconsistent installation state.

## 10. Implementation Status

The container implementation was built and used in the AWS development deployment. The deployed GLPI application was accessed successfully.

The repository includes a scheduler script and scheduler-aware entrypoint behavior. However, a separate ECS scheduler service was not deployed as part of the documented environment.

This document describes the implemented project configuration; it does not claim a production deployment or an automated GitHub Actions CI/CD pipeline.
