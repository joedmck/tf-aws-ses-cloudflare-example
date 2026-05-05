data "aws_iam_policy_document" "ses_assume" {
  statement {
    sid     = "AllowSESAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ses.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

data "aws_iam_policy_document" "ses_s3" {
  statement {
    sid    = "AllowSESPutEmailsToS3"
    effect = "Allow"

    actions = [
      "s3:PutObject",
    ]

    resources = [
      "${aws_s3_bucket.emails.arn}/*",
    ]
  }
}

resource "aws_iam_role" "ses" {
  name               = "${var.domain}-ses-s3-role"
  assume_role_policy = data.aws_iam_policy_document.ses_assume.json
}

resource "aws_iam_role_policy" "ses" {
  name   = "${var.domain}-ses-s3-policy"
  role   = aws_iam_role.ses.id
  policy = data.aws_iam_policy_document.ses_s3.json
}
