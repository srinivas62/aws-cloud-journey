# Lab 02 — Transit Gateway & Hybrid Connectivity

## Objective
Connect three VPCs through one Transit Gateway as a hub, with segmented
route tables so spokes can reach shared services but not each other
(unless you explicitly allow it).

## What you learn
- Transit Gateway vs VPC peering (when to use which, and why peering
  does not scale past a few VPCs)
- Hub-and-spoke routing and route-table segmentation
- Shared-services VPC pattern (DNS, logging, egress in one place)
- Route propagation

## Architecture

```mermaid
flowchart TB
    TGW[Transit Gateway]
    AppA[App VPC 10.1.0.0/16] --- TGW
    AppB[App VPC 10.2.0.0/16] --- TGW
    Shared[Shared Services VPC 10.3.0.0/16] --- TGW
    AppA -. no direct route .- AppB
```

```text
Transit Gateway (hub)
├── App VPC A      10.1.0.0/16  -> TGW, can reach Shared only
├── App VPC B      10.2.0.0/16  -> TGW, can reach Shared only
└── Shared VPC     10.3.0.0/16  -> TGW, reachable from A and B
```

## Steps
1. `terraform init && terraform plan && terraform apply`
2. In the Console, open VPC > Transit Gateways > Route Tables and confirm
   the two route tables: `shared` (propagates A + B) and `isolated`
   (propagates Shared only).
3. Check each VPC route table: its only non-local route is `10.0.0.0/8`
   (or the specific peer CIDRs) via the Transit Gateway attachment.
4. Note the difference from Lab 01: no VPC peering, no mesh of routes.

## Cleanup
```bash
terraform destroy
```
Destroy the VPC attachments first if Terraform reports a dependency —
`terraform destroy` handles the order, but re-run it if the first pass
leaves the Transit Gateway behind.

## Cost note
Transit Gateway: $0.05/hour per attachment + $0.02/GB processed.
A short lab session with three attachments is a few dollars at most —
destroy promptly. No NAT Gateway in this lab.

## Networking concepts covered
Transit Gateway, VPC peering (comparison), hub-and-spoke, route tables
and propagation, network segmentation, shared-services VPC, CIDR planning
across multiple VPCs.
