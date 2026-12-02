# Lab 03 — Direct Connect & Site-to-Site VPN

## Objective
Connect a simulated on-premises network to AWS over an encrypted
Site-to-Site VPN, route it with BGP, and resolve names with Route 53.
Understand where Direct Connect fits — and why this lab uses VPN to learn
the concepts without ordering a physical circuit.

## What you learn
- Site-to-Site VPN: Customer Gateway, Virtual Private Gateway, tunnels
- BGP routing over VPN (dynamic routes vs static routes)
- Direct Connect concepts: dedicated vs hosted connections, VIFs, and
  why Direct Connect is for steady, high-bandwidth hybrid traffic
- Route 53 private hosted zones for hybrid DNS

## Architecture

```mermaid
flowchart LR
    OnPrem[Simulated on-prem 192.168.0.0/16] -- IPsec / BGP --> VGW[Virtual Private Gateway]
    VGW --> VPC[AWS VPC 10.10.0.0/16]
    VPC --> R53[Route 53 private zone corp.local]
```

```text
On-prem (simulated) 192.168.0.0/16
    |  IPsec tunnel 1 + tunnel 2 (BGP, ASN 65000)
    v
Virtual Private Gateway (VGW) attached to VPC 10.10.0.0/16
    |  Route propagation into the VPC route table
    v
Private subnets + Route 53 private hosted zone corp.local
```

## Steps
1. `terraform init && terraform plan && terraform apply`
2. Confirm the VPN connection shows two tunnels in the Console
   (they will show DOWN until a real customer gateway responds — that is
   expected in this lab; the Terraform and BGP configuration is the
   learning artefact).
3. Check the VPC route table: BGP-propagated routes appear when the
   tunnel is up; static routes are the fallback.
4. Read the Direct Connect notes in `main.tf` — a real Direct Connect
   needs a physical cross-connect and is not provisioned here.

## Cleanup
```bash
terraform destroy
```
VPN connections and the VGW are removed with the VPC.

## Cost note
VPN connection: $0.05/hour per tunnel-hour while it exists. A short lab
session is under $1. No Direct Connect port is ordered in this lab
(a 1 Gbps dedicated port is $0.30/hour and is not needed to learn this).

## Networking concepts covered
Site-to-Site VPN, IPsec, Customer Gateway, Virtual Private Gateway,
BGP / ASN, route propagation, Direct Connect (concepts), Route 53
private hosted zones, hybrid DNS, hybrid connectivity.
