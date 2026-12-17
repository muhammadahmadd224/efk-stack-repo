resource "aws_backup_vault" "main" {
  name          = "bootcamp-vault"
  force_destroy = true
}

resource "aws_backup_vault" "singapore" {
  provider      = aws.singapore
  name          = "bootcamp-vault-sg"
  force_destroy = true
}

resource "aws_backup_plan" "daily" {
  name = "bootcamp-daily"

  rule {
    rule_name         = "daily-keep-7-days"
    target_vault_name = aws_backup_vault.main.name
    schedule          = "cron(0 2 * * ? *)"

    lifecycle {
      delete_after = 7
    }

    copy_action {
      destination_vault_arn = aws_backup_vault.singapore.arn

      lifecycle {
        delete_after = 7
      }
    }
  }
}
