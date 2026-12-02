output "transit_gateway_id" {
  description = "ID of the hub Transit Gateway"
  value       = aws_ec2_transit_gateway.hub.id
}

output "vpc_ids" {
  description = "IDs of the three spoke VPCs"
  value       = { for k, v in aws_vpc.spoke : k => v.id }
}

output "attachment_ids" {
  description = "IDs of the Transit Gateway VPC attachments"
  value       = { for k, v in aws_ec2_transit_gateway_vpc_attachment.spoke : k => v.id }
}
