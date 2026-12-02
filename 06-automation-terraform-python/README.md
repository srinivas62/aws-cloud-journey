# Lab 06 — Automation with Terraform + Python / Ansible

## Objective
Stop clicking in the Console. Provision a VPC with Terraform, then verify
and document it with a Python script and an Ansible playbook — the same
automation loop used in real network operations.

## What you learn
- Terraform as the source of truth: plan, apply, destroy, and state
- Python (boto3) to read back what Terraform created and check it
- Ansible to run repeatable checks against the provisioned network
- Why automation matters: repeatability, review, and no manual drift

## Architecture

```mermaid
flowchart LR
    You((You)) --> TF[Terraform apply]
    TF --> VPC[VPC 10.40.0.0/16]
    VPC --> Py[Python check: provision_vpc.py]
    Py --> Report[Report: subnets, routes, SGs]
    You --> Ans[Ansible playbook]
    Ans --> VPC
```

## Steps
1. `terraform init && terraform plan && terraform apply`
2. Run the Python check (sample/mock mode works without AWS — see below):
   ```bash
   pip install -r requirements.txt
   python3 provision_vpc.py --vpc-id <vpc-id-from-terraform-output> --region us-east-1
   # No AWS credentials? Run the mock check instead:
   python3 provision_vpc.py --mock
   ```
3. Run the Ansible check:
   ```bash
   ansible-playbook ansible/check.yml
   ```
4. Compare the Python report with the Terraform output — they should agree.

## Cleanup
```bash
terraform destroy
```
Delete the generated `report.json` if you do not want to keep it; it is
gitignored by default in this lab's parent `.gitignore` only if listed —
keep reports out of git by hand.

## Cost note
$0 with NAT off. The VPC, subnets, and Security Groups in this lab have
no hourly charge. Destroy after the session anyway.

## Networking concepts covered
Infrastructure as Code, Terraform state, Python/boto3, Ansible,
automation for provisioning and verification, repeatability, least-privilege
automation (use an IAM role/user with only the permissions the lab needs).
