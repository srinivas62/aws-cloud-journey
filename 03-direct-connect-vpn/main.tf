terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_vpc" "main" {
  cidr_block           = "10.10.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "lab03-vpc"
    Lab  = "03-direct-connect-vpn"
  }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet("10.10.0.0/16", 8, count.index + 1)
  availability_zone = "${var.aws_region}${count.index == 0 ? "a" : "b"}"
  tags = {
    Name = "lab03-private-${count.index + 1}"
  }
}

resource "aws_vpn_gateway" "main" {
  vpc_id          = aws_vpc.main.id
  amazon_side_asn = 64512
  tags = {
    Name = "lab03-vgw"
  }
}

resource "aws_vpn_gateway_route_propagation" "main" {
  vpn_gateway_id = aws_vpn_gateway.main.id
  route_table_id = aws_vpc.main.main_route_table_id
}

# Simulated on-premises customer gateway.
# Replace 203.0.113.10 with your real on-prem public IP before applying
# against a real device. 203.0.113.0/24 is documentation-only (RFC 5737).
resource "aws_customer_gateway" "onprem" {
  bgp_asn    = 65000
  ip_address = "203.0.113.10"
  type       = "ipsec.1"
  tags = {
    Name = "lab03-onprem-cgw"
  }
}

resource "aws_vpn_connection" "main" {
  vpn_gateway_id      = aws_vpn_gateway.main.id
  customer_gateway_id = aws_customer_gateway.onprem.id
  type                = "ipsec.1"
  static_routes_only  = false
  tags = {
    Name = "lab03-vpn"
  }
}

# Static fallback route to on-prem, used if BGP is not advertising.
resource "aws_vpn_connection_route" "onprem" {
  destination_cidr_block = "192.168.0.0/16"
  vpn_connection_id      = aws_vpn_connection.main.id
}

# Direct Connect is NOT provisioned here — it needs a physical
# cross-connect / Letter of Authorisation. Concepts to know:
# - Dedicated connection: 1/10/100 Gbps port at an AWS Direct Connect location
# - Hosted connection: via a Direct Connect partner
# - Private VIF: to a VPC via a Virtual Private Gateway (like this lab's VGW)
# - Public VIF: to AWS public services; Transit VIF: to a Transit Gateway
# This lab's VPN + BGP is the low-cost way to learn the routing model.

resource "aws_route53_zone" "private" {
  name = "corp.local"
  vpc {
    vpc_id = aws_vpc.main.id
  }
  comment = "Lab 03 private hosted zone for hybrid DNS"
  tags = {
    Name = "lab03-corp-local"
  }
}

resource "aws_route53_record" "app" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "app.corp.local"
  type    = "A"
  ttl     = 300
  records = ["10.10.1.10"]
}
