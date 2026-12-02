# Lab 01 — VPC Networking Fundamentals

## Objective
Build a production-shaped, multi-tier VPC from scratch with Terraform and
understand how every packet gets in, out, and between tiers.

## What you learn
- CIDR planning and subnetting (`10.0.0.0/16` split across 2 AZs)
- Public vs private subnets, Internet Gateway, and route tables
- Security Groups (stateful) vs NACLs (stateless)
- Why a private subnet has no direct route to the internet

## Architecture

```mermaid
flowchart TB
    Internet((Internet)) --> IGW[Internet Gateway]
    IGW --> PubA[Public subnet 10.0.1.0/24 - AZ-a]
    IGW --> PubB[Public subnet 10.0.2.0/24 - AZ-b]
    PubA -. NAT optional .-> PrivA[Private subnet 10.0.11.0/24 - AZ-a]
    PubB -. NAT optional .-> PrivB[Private subnet 10.0.12.0/24 - AZ-b]
```

```text
VPC 10.0.0.0/16
├── Public  10.0.1.0/24 (us-east-1a)  -> 0.0.0.0/0 via IGW
├── Public  10.0.2.0/24 (us-east-1b)  -> 0.0.0.0/0 via IGW
├── Private 10.0.11.0/24 (us-east-1a) -> no internet route (NAT off)
└── Private 10.0.12.0/24 (us-east-1b) -> no internet route (NAT off)
```

## Steps
1. `terraform init`
2. `terraform plan` — read the plan; check the CIDRs and route tables.
3. `terraform apply`
4. In the AWS Console, open VPC > Route Tables and confirm the public
   route table has `0.0.0.0/0 -> igw-...` and the private tables do not.
5. Confirm the Security Groups allow only what the README in `main.tf` says.

## Cleanup
```bash
terraform destroy
```
Always destroy in the same session. Do not leave the VPC running.

## Cost note
$0 with NAT off. If you set `enable_nat_gateway = true` for a demo,
~$32–36/month pro-rated — destroy it the same day.

## Networking concepts covered
VPC, CIDR/subnetting, Internet Gateway, route tables, public/private
subnets, Security Groups, NACLs, availability zones, IP addressing.
