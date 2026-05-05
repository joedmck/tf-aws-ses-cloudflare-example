# Terraform AWS SES + Cloudflare DNS Example

Example Terraform for deploying AWS SES for sending and receiving, using Cloudflare as your nameserver. Received emails are stored in an S3 bucket.

Configures DKIM, DMARC, SPF.

Two deployments:
1. `account/` - deploys resources required once for the target AWS account (rather than per-domain)
1. `domain/` - deploys resources for each domain you want to setup/configure.

## Instructions

1. Add remote state configuration in both `account/state.tf` and `domain/state.tf`.
1. Copy `_.auto.tfvars.example` to `_.auto.tfvars` within both `account/` and `domain/`
1. Complete variables in the `_.auto.tfvars` files
1. Within `account/` Run `terraform init` and `terraform apply`
1. Within `domain/`, run:
  1. `terraform init`
  1. `terraform apply -exclude cloudflare_dns_record.verification -exclude cloudflare_dns_record.dkim`
  1. `terraform apply`
