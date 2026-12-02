# AWS Cloud Journey

> My hands-on AWS learning log and labs — IAM, VPC, EC2, Terraform, networking

This repo is my structured, hands-on AWS learning journey, built around the
networking concepts I use as a **Senior Cloud Network Engineer** — VPC design,
hybrid connectivity, routing, network security, and automation.

**This is a learning lab repo.** The labs are hands-on exercises I built to
practise AWS networking, not production systems and not claims about work I
did for an employer. Where a lab touches a concept I use at work (VPC,
Transit Gateway, VPN, Route 53, CloudWatch), it is labelled as a lab
re-creation of that concept.

## About me

- **Srinivasulu Manjula** — Senior Cloud Network Engineer | AWS | Azure | Multi-Cloud Networking | Network Security | Terraform | Python | AIOps
- **Location:** Indiana, USA — open to relocation across the USA
- **Contact:** srinivasulumanjula476@gmail.com
- **GitHub:** https://github.com/srinivas62
- **Experience:** AWS — Senior Cloud Network Engineer (Oct 2025–Nov 2026) ·
  CVS Pharmacy — Cloud Network Engineer (May 2024–Oct 2025) ·
  HCL Technologies — Cloud Network Engineer / Network Engineer (Nov 2020–Jul 2023)
- **Certifications:** CCNA, Microsoft Certified: Azure Fundamentals,
  Microsoft Certified: Azure Developer Associate
- **Education:** MS in Information Technology, Valparaiso University

## Skills practised in this repo

| Area | Skills |
|---|---|
| AWS networking | VPC, subnets, route tables, Internet Gateway, NAT Gateway, VPC Peering, Transit Gateway, Direct Connect, Site-to-Site VPN, Route 53, VPC Endpoints, VPC Flow Logs, Network Firewall, Elastic Load Balancing |
| Kubernetes / EKS | EKS clusters, managed node groups, VPC CNI, pod networking, Ingress / ALB, Network Policies, CoreDNS, IRSA, Container Insights |
| Routing | BGP, OSPF, static routing, route propagation, CIDR / subnetting |
| Security & monitoring | Security Groups, NACLs, network segmentation, CloudWatch, CloudWatch alarms, VPC Flow Logs |
| Automation / IaC | Terraform, Python, Ansible, Git, Infrastructure as Code |
| Core networking | TCP/IP, DNS, DHCP, VLAN, MPLS, IPsec VPN, load balancing |

## Learning path — labs index

Work through the labs in order. Each lab is self-contained and ends with
`terraform destroy`.

| # | Lab | Networking concepts | What you build |
|---|---|---|---|
| 01 | [01-vpc-networking-fundamentals](01-vpc-networking-fundamentals/) | VPC, CIDR, subnets, IGW, route tables, SGs, NACLs | Multi-tier VPC, 10.0.0.0/16, 2 AZs, public + private subnets |
| 02 | [02-transit-gateway-hybrid](02-transit-gateway-hybrid/) | Transit Gateway, VPC peering, segmentation, shared services | Hub-and-spoke: 3 VPCs via one Transit Gateway, route tables per spoke |
| 03 | [03-direct-connect-vpn](03-direct-connect-vpn/) | Site-to-Site VPN, Direct Connect, BGP, Route 53 | VPN to a simulated on-premises network, BGP routing, private DNS |
| 04 | [04-network-security-monitoring](04-network-security-monitoring/) | Network Firewall, SGs, Flow Logs, CloudWatch alarms | Stateful firewall, Flow Logs to CloudWatch, rejected-traffic alarm |
| 05 | [05-load-balancing-dns](05-load-balancing-dns/) | ELB / ALB, Route 53, health checks, HA | ALB across 2 AZs, Route 53 record, health-check-driven failover |
| 06 | [06-automation-terraform-python](06-automation-terraform-python/) | Terraform + Python / Ansible automation | Scripted VPC provisioning, config checks, repeatable deploys |
| 07 | [07-kubernetes-eks-networking](07-kubernetes-eks-networking/) | EKS, VPC CNI, Ingress / ALB, Network Policies, IRSA, CoreDNS | EKS cluster in a VPC, ALB Ingress, pod networking and segmentation |

## How to use this repo

```bash
# Clone
git clone https://github.com/srinivas62/aws-cloud-journey.git
cd aws-cloud-journey

# Pick a lab, e.g. Lab 01
cd 01-vpc-networking-fundamentals
terraform init
terraform plan
terraform apply
# ... explore, take screenshots, then ALWAYS clean up:
terraform destroy
```

Each lab README has its own Objective, Architecture, Steps, Cleanup, Cost
note, and Networking concepts covered. Start with Lab 01 even if you know
VPCs — it sets the CIDR and tagging conventions the later labs reuse.

### Prerequisites

- An AWS account (I use one with $200 in credits — see guardrails below)
- Terraform >= 1.5, AWS CLI v2, Python 3.12+
- AWS region: `us-east-1` unless a lab says otherwise

## Cost guardrails — $200 AWS credits

**Read this before you run `terraform apply` anywhere in this repo.**

- **Set billing alarms first**, in the AWS Console (Billing > Budgets / CloudWatch):
  alarms at **$10, $25, and $50**. Do not deploy a lab without them.
- **NAT Gateway is OFF by default in every lab** (`enable_nat_gateway = false`).
  A NAT Gateway costs ~$32–36/month if left running, plus data charges.
  Enable it only for a short demo, then destroy it.
- **Use t3.micro (Free Tier) for any EC2 in a lab**, `us-east-1`, and
  `terraform destroy` straight after each lab. Estimated cost per lab if
  destroyed promptly: **$0–$5** with NAT off; $5–20 if NAT was on briefly.
  **Lab 07 is the exception: EKS costs ~$0.10/hour for the control plane,
  so a 2–3 hour session is ~$3–$5 total — destroy it the same day, never
  leave it running overnight.**
- **Never leave a lab running overnight.** The labs are designed to be
  deployed, observed, screenshotted, and destroyed in one session.
- **Never commit AWS keys, `.tfvars`, `.tfstate`, or `.env` files.**
  All of these are in `.gitignore`. Use environment variables or AWS SSO /
  `aws configure` locally instead.

## Repo structure

```text
aws-cloud-journey/
├── README.md
├── PUSH-INSTRUCTIONS.md
├── LICENSE
├── .gitignore
├── 01-vpc-networking-fundamentals/   # VPC, subnets, IGW, SGs, NACLs
├── 02-transit-gateway-hybrid/        # Transit Gateway hub-and-spoke
├── 03-direct-connect-vpn/            # Site-to-Site VPN, BGP, Route 53
├── 04-network-security-monitoring/    # Firewall, Flow Logs, CloudWatch
├── 05-load-balancing-dns/            # ALB, Route 53, health checks
├── 06-automation-terraform-python/    # Terraform + Python/Ansible
└── 07-kubernetes-eks-networking/      # EKS, VPC CNI, ALB Ingress, Network Policies
    ├── manifests/                     # Deployment, Service, Ingress, NetworkPolicy
    └── scripts/                       # check-eks-networking.sh
```

## Skills demonstrated

By the end of this journey you can see, in code rather than in claims:
designing a multi-tier VPC, segmenting networks with a Transit Gateway,
connecting hybrid networks over VPN/BGP, securing a VPC with firewall +
Flow Logs, making a service highly available behind an ALB, automating
all of it with Terraform and Python, and running a workload on EKS with
VPC CNI pod networking, ALB Ingress, and Network Policies.

## Contact

- GitHub: https://github.com/srinivas62
- Email: srinivasulumanjula476@gmail.com
