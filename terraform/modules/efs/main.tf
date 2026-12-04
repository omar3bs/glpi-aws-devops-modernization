resource "aws_efs_file_system" "glpi" {
  creation_token = "${var.project_name}-${var.environment}-efs"

  encrypted        = true
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  lifecycle_policy {
    transition_to_ia = "AFTER_30_DAYS"
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-efs"
  }
}

resource "aws_efs_mount_target" "private" {
  count = length(var.private_subnet_ids)

  file_system_id  = aws_efs_file_system.glpi.id
  subnet_id       = var.private_subnet_ids[count.index]
  security_groups = [var.efs_security_group_id]
}

resource "aws_efs_access_point" "glpi" {
  file_system_id = aws_efs_file_system.glpi.id

  posix_user {
    uid = 33
    gid = 33
  }

  root_directory {
    path = "/glpi"

    creation_info {
      owner_uid   = 33
      owner_gid   = 33
      permissions = "0775"
    }
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-glpi-access-point"
  }
}

resource "aws_efs_access_point" "config" {
  file_system_id = aws_efs_file_system.glpi.id

  posix_user {
    uid = 33
    gid = 33
  }

  root_directory {
    path = "/glpi-config"

    creation_info {
      owner_uid   = 33
      owner_gid   = 33
      permissions = "0775"
    }
  }

  tags = {
    Name = "${var.project_name}-${var.environment}-config-access-point"
  }
}
