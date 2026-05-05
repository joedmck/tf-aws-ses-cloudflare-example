variable "region" {
  type = string
}

variable "domain" {
  type = string
}

variable "cf_zone_id" {
  type = string
}

variable "cf_api_token" {
  type      = string
  sensitive = true
}

variable "destination_bucket_name" {
  type = string
}
