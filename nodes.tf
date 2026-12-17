data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "node" {
  for_each               = local.nodes
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = "t3.micro"
  subnet_id              = each.value
  vpc_security_group_ids = [aws_security_group.app.id]
  iam_instance_profile   = aws_iam_instance_profile.app.name

  root_block_device {
    tags = each.key == "a" ? { Backup = "daily" } : {}
  }

  user_data = <<-EOT
    #!/bin/bash
    dnf install -y amazon-efs-utils python3-pip
    mkdir -p /mnt/shared
    mount -t efs -o tls ${aws_efs_file_system.shared.id}:/ /mnt/shared
    echo "${aws_efs_file_system.shared.id}:/ /mnt/shared efs _netdev,tls 0 0" >> /etc/fstab
  EOT

  depends_on = [aws_efs_mount_target.mt]
  tags       = { Name = "lab4-node-${each.key}" }
}
