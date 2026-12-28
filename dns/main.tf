terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.25.0"
    }
  }
  backend "s3" {
    bucket = "s3-bucket-2-killinmac-743610859890"
    key    = "dns/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" {
  region = "ap-south-1"
}

provider "aws" {
  alias  = "us"
  region = "us-east-1"
}

variable "mumbai_lb" {
  description = "EXTERNAL-IP of frontend-external in Mumbai"
  type        = string
}

variable "virginia_lb" {
  description = "EXTERNAL-IP of frontend-external in Virginia"
  type        = string
}

# The load balancer name is the part of its address before the first "-"
data "aws_elb" "mumbai" {
  name = split("-", var.mumbai_lb)[0]
}

data "aws_elb" "virginia" {
  provider = aws.us
  name     = split("-", var.virginia_lb)[0]
}

resource "aws_route53_zone" "site" {
  name = "skullt.online"
}

resource "aws_route53_health_check" "mumbai" {
  fqdn              = data.aws_elb.mumbai.dns_name
  port              = 80
  type              = "HTTP"
  resource_path     = "/_healthz"
  request_interval  = 30
  failure_threshold = 3
  tags              = { Name = "shop-mumbai" }
}

locals {
  names = toset(["skullt.online", "www.skullt.online"])
}

resource "aws_route53_record" "primary" {
  for_each        = local.names
  zone_id         = aws_route53_zone.site.zone_id
  name            = each.value
  type            = "A"
  set_identifier  = "mumbai"
  health_check_id = aws_route53_health_check.mumbai.id

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = data.aws_elb.mumbai.dns_name
    zone_id                = data.aws_elb.mumbai.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "secondary" {
  for_each       = local.names
  zone_id        = aws_route53_zone.site.zone_id
  name           = each.value
  type           = "A"
  set_identifier = "virginia"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = data.aws_elb.virginia.dns_name
    zone_id                = data.aws_elb.virginia.zone_id
    evaluate_target_health = true
  }
}

output "name_servers" {
  value = aws_route53_zone.site.name_servers
}
