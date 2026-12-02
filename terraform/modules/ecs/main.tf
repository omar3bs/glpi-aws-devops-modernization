resource "aws_ecs_cluster" "glpi" {
  name = "${var.project_name}-${var.environment}-cluster"

  tags = {
    Name = "${var.project_name}-${var.environment}-cluster"
  }
}

resource "aws_cloudwatch_log_group" "glpi" {
  name              = "/ecs/${var.project_name}/${var.environment}/glpi"
  retention_in_days = 7

  tags = {
    Name = "${var.project_name}-${var.environment}-logs"
  }
}

resource "aws_iam_role" "execution" {
  name = "${var.project_name}-${var.environment}-ecs-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "execution" {
  role       = aws_iam_role.execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "secrets" {
  name = "${var.project_name}-${var.environment}-read-db-secret"
  role = aws_iam_role.execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "secretsmanager:GetSecretValue"
      ]
      Resource = var.db_secret_arn
    }]
  })
}

resource "aws_ecs_task_definition" "glpi" {
  family                   = "${var.project_name}-${var.environment}-glpi"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = aws_iam_role.execution.arn

  container_definitions = jsonencode([
    {
      name      = "glpi"
      image     = "${var.ecr_repository_url}:${var.image_tag}"
      essential = true

      portMappings = [{
        containerPort = 8080
        hostPort      = 8080
        protocol      = "tcp"
      }]

      environment = [
        { name = "DB_HOST", value = var.db_endpoint },
        { name = "DB_NAME", value = var.db_name },
        { name = "DB_PORT", value = "3306" },
        { name = "DB_SSL_CA", value = "/etc/ssl/certs/rds-ca-bundle.pem" },
        { name = "GLPI_AUTO_INSTALL", value = "true" }
      ]

      secrets = [
        {
          name      = "DB_USER"
          valueFrom = "${var.db_secret_arn}:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "${var.db_secret_arn}:password::"
        }
      ]

      mountPoints = [
        {
          sourceVolume  = "glpi-files"
          containerPath = "/var/www/glpi/files"
          readOnly      = false
        },
        {
          sourceVolume  = "glpi-config"
          containerPath = "/var/www/glpi/config"
          readOnly      = false
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.glpi.name
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "glpi"
        }
      }
    }
  ])

  volume {
    name = "glpi-files"

    efs_volume_configuration {
      file_system_id     = var.efs_file_system_id
      transit_encryption = "ENABLED"

      authorization_config {
        access_point_id = var.efs_access_point_id
        iam             = "DISABLED"
      }
    }
  }

  volume {
    name = "glpi-config"

    efs_volume_configuration {
      file_system_id     = var.efs_file_system_id
      transit_encryption = "ENABLED"

      authorization_config {
        access_point_id = var.efs_config_access_point_id
        iam             = "DISABLED"
      }
    }
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-task"
  }
}

resource "aws_ecs_service" "glpi" {
  name            = "${var.project_name}-${var.environment}-service"
  cluster         = aws_ecs_cluster.glpi.id
  task_definition = aws_ecs_task_definition.glpi.arn
  desired_count   = var.desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = var.private_subnet_ids
    security_groups  = [var.ecs_security_group_id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = var.alb_target_group_arn
    container_name   = "glpi"
    container_port   = 8080
  }

  health_check_grace_period_seconds = 180

  depends_on = [
    aws_iam_role_policy_attachment.execution,
    aws_iam_role_policy.secrets
  ]

  tags = {
    Name = "${var.project_name}-${var.environment}-service"
  }
}
