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
  cidr_block           = "10.20.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "lab04-vpc"
    Lab  = "04-network-security-monitoring"
  }
}

resource "aws_subnet" "firewall" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.20.1.0/24"
  availability_zone = "${var.aws_region}a"
  tags = {
    Name = "lab04-firewall-subnet"
  }
}

resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.20.11.0/24"
  availability_zone = "${var.aws_region}a"
  tags = {
    Name = "lab04-private-subnet"
  }
}

resource "aws_networkfirewall_rule_group" "blocklist" {
  capacity = 100
  name     = "lab04-blocklist"
  type     = "STATEFUL"
  rule_group {
    rules_source {
      rules_string = <<-RULES
        drop tcp any any -> any 80 (msg:"Block example bad domain test"; sid:1; rev:1;)
        alert tcp any any -> any 443 (msg:"TLS outbound observed"; sid:2; rev:1;)
      RULES
    }
  }
  tags = {
    Name = "lab04-blocklist"
  }
}

resource "aws_networkfirewall_firewall_policy" "main" {
  name = "lab04-policy"
  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    stateful_rule_group_reference {
      resource_arn = aws_networkfirewall_rule_group.blocklist.arn
    }
  }
  tags = {
    Name = "lab04-policy"
  }
}

resource "aws_networkfirewall_firewall" "main" {
  name                = "lab04-firewall"
  firewall_policy_arn = aws_networkfirewall_firewall_policy.main.arn
  vpc_id              = aws_vpc.main.id
  subnet_mapping {
    subnet_id = aws_subnet.firewall.id
  }
  tags = {
    Name = "lab04-firewall"
  }
}

resource "aws_security_group" "app" {
  name        = "lab04-app-sg"
  description = "Least-privilege: app tier only, no public ingress"
  vpc_id      = aws_vpc.main.id
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    cidr_blocks     = ["10.20.0.0/16"]
    description     = "App traffic from inside the VPC only"
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "lab04-app-sg"
  }
}

resource "aws_cloudwatch_log_group" "flow_logs" {
  name              = "/aws/vpc/flow-logs/lab04"
  retention_in_days = 7
  tags = {
    Name = "lab04-flow-logs"
  }
}

resource "aws_iam_role" "flow_logs" {
  name = "lab04-flow-logs-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "flow_logs" {
  name = "lab04-flow-logs-policy"
  role = aws_iam_role.flow_logs.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ]
      Resource = "*"
    }]
  })
}

resource "aws_flow_log" "main" {
  vpc_id               = aws_vpc.main.id
  traffic_type         = "ALL"
  log_destination_type = "cloud-watch-logs"
  log_destination      = aws_cloudwatch_log_group.flow_logs.arn
  iam_role_arn         = aws_iam_role.flow_logs.arn
  tags = {
    Name = "lab04-flow-log"
  }
}

resource "aws_cloudwatch_log_metric_filter" "rejected" {
  name           = "lab04-rejected-traffic"
  pattern        = "{ $.action = \"REJECT\" }"
  log_group_name = aws_cloudwatch_log_group.flow_logs.name
  metric_transformation {
    name      = "RejectedTraffic"
    namespace = "Lab04/Network"
    value     = "1"
  }
}

resource "aws_cloudwatch_metric_alarm" "rejected" {
  alarm_name          = "lab04-rejected-traffic-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "RejectedTraffic"
  namespace           = "Lab04/Network"
  period              = 300
  statistic           = "Sum"
  threshold           = 10
  alarm_description   = "More than 10 rejected flows in 5 minutes — investigate the source."
  tags = {
    Name = "lab04-rejected-alarm"
  }
}
