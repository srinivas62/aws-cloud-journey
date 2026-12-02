output "vpn_connection_id" {
  description = "ID of the Site-to-Site VPN connection"
  value       = aws_vpn_connection.main.id
}

output "vpn_gateway_id" {
  description = "ID of the Virtual Private Gateway"
  value       = aws_vpn_gateway.main.id
}

output "vpc_id" {
  description = "ID of the lab VPC"
  value       = aws_vpc.main.id
}

output "private_zone_id" {
  description = "ID of the Route 53 private hosted zone"
  value       = aws_route53_zone.private.zone_id
}
