output "efs_id" {
  value = aws_efs_file_system.shared.id
}

output "efs_arn" {
  value = aws_efs_file_system.shared.arn
}

output "node_ids" {
  value = { for k, i in aws_instance.node : k => i.id }
}
