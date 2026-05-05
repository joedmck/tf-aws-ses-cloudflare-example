resource "aws_ses_domain_identity" "domain" {
  domain = var.domain
}

resource "aws_ses_domain_dkim" "domain" {
  domain = aws_ses_domain_identity.domain.domain
}

resource "aws_ses_domain_mail_from" "domain" {
  domain           = aws_ses_domain_identity.domain.domain
  mail_from_domain = "ses.${aws_ses_domain_identity.domain.domain}"
}

resource "aws_ses_receipt_rule" "s3" {
  name          = "${aws_ses_domain_identity.domain.domain}-all-to-s3"
  rule_set_name = data.aws_ses_active_receipt_rule_set.ruleset.rule_set_name
  enabled       = true

  recipients = [aws_ses_domain_identity.domain.domain]

  s3_action {
    bucket_name  = aws_s3_bucket.emails.id
    iam_role_arn = aws_iam_role.ses.arn
    position     = 1
  }

  depends_on = [
    aws_iam_role.ses,
    aws_iam_role_policy.ses,
  ]
}

resource "cloudflare_dns_record" "inbound" {
  zone_id  = var.cf_zone_id
  name     = aws_ses_domain_identity.domain.domain
  ttl      = 600
  type     = "MX"
  comment  = "Inbound MX record"
  content  = "inbound-smtp.${var.region}.amazonaws.com"
  priority = 10
  proxied  = false
}

resource "cloudflare_dns_record" "verification" {
  zone_id = var.cf_zone_id
  name    = "_amazonses.${aws_ses_domain_identity.domain.domain}"
  ttl     = 600
  type    = "TXT"
  comment = "Domain verification record"
  content = "\"${aws_ses_domain_identity.domain.verification_token}\""
  proxied = false
}

resource "cloudflare_dns_record" "dkim" {
  for_each = toset(aws_ses_domain_dkim.domain.dkim_tokens)

  zone_id = var.cf_zone_id
  name    = "${each.value}._domainkey"
  ttl     = 600
  type    = "CNAME"
  comment = "DKIM record ${each.key}"
  content = "${each.value}.dkim.amazonses.com"
  proxied = false

  depends_on = [aws_ses_domain_dkim.domain]
}

resource "cloudflare_dns_record" "dmarc" {
  zone_id = var.cf_zone_id
  name    = "_dmarc.${aws_ses_domain_identity.domain.domain}"
  ttl     = 600
  type    = "TXT"
  comment = "DMARC record"
  content = "\"v=DMARC1; p=none;\""
  proxied = false
}

resource "cloudflare_dns_record" "mail_from" {
  zone_id  = var.cf_zone_id
  name     = aws_ses_domain_mail_from.domain.mail_from_domain
  ttl      = 600
  type     = "MX"
  comment  = "Mail From MX record"
  content  = "feedback-smtp.${var.region}.amazonses.com"
  priority = 10
  proxied  = false
}

resource "cloudflare_dns_record" "spf" {
  zone_id = var.cf_zone_id
  name    = aws_ses_domain_mail_from.domain.mail_from_domain
  ttl     = 600
  type    = "TXT"
  comment = "SPF record"
  content = "\"v=spf1 include:amazonses.com ~all\""
  proxied = false
}
