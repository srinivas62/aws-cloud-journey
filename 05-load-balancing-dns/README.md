# Lab 05 — Load Balancing & DNS

## Objective
Put a service behind an Application Load Balancer across two AZs, point
Route 53 at it, and prove high availability with health checks.

## What you learn
- ALB vs NLB vs CLB, and why ALB fits HTTP services
- Target groups, health checks, and deregistration delay
- Route 53: hosted zones, alias records, routing policies
- High availability: what happens when one AZ / one target fails

## Architecture

```mermaid
flowchart LR
    User((User)) --> R53[Route 53 app.example.com]
    R53 --> ALB[Application Load Balancer]
    ALB --> T1[Target AZ-a]
    ALB --> T2[Target AZ-b]
```

## Steps
1. `terraform init && terraform plan && terraform apply`
2. Open the ALB DNS name from the Terraform output in a browser — you
   should reach the service.
3. In EC2 > Target Groups, confirm both targets are `healthy`.
4. Stop one target (or fail its health check) and confirm the ALB
   keeps serving from the other AZ, then restores it.
5. Confirm the Route 53 alias record resolves to the ALB.

## Cleanup
```bash
terraform destroy
```
The ALB is the expensive part if left running — destroy in the same session.

## Cost note
ALB: ~$0.0225/hour + LCU charges. A short lab session is under $1.
No NAT Gateway in this lab. EC2 targets are t3.micro (Free Tier).

## Networking concepts covered
Elastic Load Balancing, ALB, target groups, health checks, Route 53,
alias records, DNS, high availability, multi-AZ design.
