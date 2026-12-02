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

locals {
  vpcs = {
    app_a  = "10.1.0.0/16"
    app_b  = "10.2.0.0/16"
    shared = "10.3.0.0/16"
  }
}

resource "aws_vpc" "spoke" {
  for_each             = local.vpcs
  cidr_block           = each.value
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "lab02-${each.key}"
    Lab  = "02-transit-gateway-hybrid"
  }
}

resource "aws_subnet" "tgw" {
  for_each          = local.vpcs
  vpc_id            = aws_vpc.spoke[each.key].id
  cidr_block        = cidrsubnet(each.value, 8, 1)
  availability_zone = "${var.aws_region}a"
  tags = {
    Name = "lab02-${each.key}-tgw-subnet"
  }
}

resource "aws_ec2_transit_gateway" "hub" {
  description                     = "Lab 02 hub Transit Gateway"
  default_route_table_association = "disable"
  default_route_table_propagation = "disable"
  tags = {
    Name = "lab02-tgw"
    Lab  = "02-transit-gateway-hybrid"
  }
}

resource "aws_ec2_transit_gateway_vpc_attachment" "spoke" {
  for_each           = local.vpcs
  subnet_ids         = [aws_subnet.tgw[each.key].id]
  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  vpc_id             = aws_vpc.spoke[each.key].id
  tags = {
    Name = "lab02-attach-${each.key}"
  }
}

# Segmented route tables: spokes reach Shared only; Shared reaches both.
resource "aws_ec2_transit_gateway_route_table" "isolated" {
  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  tags = {
    Name = "lab02-isolated-rt"
  }
}

resource "aws_ec2_transit_gateway_route_table" "shared" {
  transit_gateway_id = aws_ec2_transit_gateway.hub.id
  tags = {
    Name = "lab02-shared-rt"
  }
}

resource "aws_ec2_transit_gateway_route_table_association" "spoke_isolated" {
  for_each                       = toset(["app_a", "app_b"])
  transit_gateway_attachment_id = aws_ec2_transit_gateway_vpc_attachment.spoke[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated.id
}

resource "aws_ec2_transit_gateway_route_table_association" "shared" {
  transit_gateway_attachment_id = aws_ec2_transit_gateway_vpc_attachment.spoke["shared"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.shared.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "spoke_to_shared" {
  for_each                       = toset(["app_a", "app_b"])
  transit_gateway_attachment_id = aws_ec2_transit_gateway_vpc_attachment.spoke[each.key].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.shared.id
}

resource "aws_ec2_transit_gateway_route_table_propagation" "shared_to_isolated" {
  transit_gateway_attachment_id = aws_ec2_transit_gateway_vpc_attachment.spoke["shared"].id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.isolated.id
}

resource "aws_route_table" "spoke" {
  for_each = local.vpcs
  vpc_id   = aws_vpc.spoke[each.key].id
  route {
    cidr_block         = "10.0.0.0/8"
    transit_gateway_id = aws_ec2_transit_gateway.hub.id
  }
  tags = {
    Name = "lab02-${each.key}-rt"
  }
}

resource "aws_route_table_association" "spoke" {
  for_each       = local.vpcs
  subnet_id      = aws_subnet.tgw[each.key].id
  route_table_id = aws_route_table.spoke[each.key].id
}
