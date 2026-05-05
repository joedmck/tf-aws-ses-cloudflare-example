resource "aws_ses_receipt_rule_set" "ruleset" {
  rule_set_name = var.ses_receipt_ruleset_name
}

resource "aws_ses_active_receipt_rule_set" "ruleset" {
  rule_set_name = aws_ses_receipt_rule_set.ruleset.rule_set_name
}
