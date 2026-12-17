locals {
  nodes = {
    a = sort(data.aws_subnets.default.ids)[0]
    b = sort(data.aws_subnets.default.ids)[1]
  }
}

resource "aws_efs_file_system" "shared" {
  encrypted = true
  tags = {
    Name   = "bootcamp-efs"
    Backup = "daily"
  }
}

resource "aws_efs_mount_target" "mt" {
  for_each        = local.nodes
  file_system_id  = aws_efs_file_system.shared.id
  subnet_id       = each.value
  security_groups = [aws_security_group.efs.id]
}
