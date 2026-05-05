data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_ses_active_receipt_rule_set" "ruleset" {}
