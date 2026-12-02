# Lab 04 — Network Security & Monitoring

## Objective
Secure a VPC with defence in depth — Security Groups, a stateful
AWS Network Firewall, and VPC Flow Logs — then prove it works by
watching rejected traffic in CloudWatch.

## What you learn
- Security Groups (stateful, instance-level) vs NACLs (stateless, subnet-level)
- AWS Network Firewall: stateful rule groups, domain filtering, alert vs drop
- VPC Flow Logs: what is logged, where it goes, and how to query it
- CloudWatch Logs Insights and metric-filter alarms for rejected traffic

## Architecture

```mermaid
flowchart LR
    Internet((Internet)) --> FW[AWS Network Firewall]
    FW --> VPC[VPC 10.20.0.0/16]
    VPC --> FlowLogs[VPC Flow Logs]
    FlowLogs --> CW[CloudWatch Logs]
    CW --> Alarm[CloudWatch Alarm: rejected traffic]
```

## Steps
1. `terraform init && terraform plan && terraform apply`
2. Open CloudWatch > Log groups > `/aws/vpc/flow-logs/lab04` and confirm
   log streams appear.
3. Run a CloudWatch Logs Insights query, for example:
   ```
   fields @timestamp, srcAddr, dstAddr, dstPort, action
   | filter action = "REJECT"
   | sort @timestamp desc
   | limit 20
   ```
4. Confirm the Network Firewall rule group blocks the test domain and
   the alarm fires when rejected traffic crosses the threshold.

## Cleanup
```bash
terraform destroy
```
Flow Logs and the firewall are removed with the VPC. The CloudWatch
log group has a 7-day retention so it does not keep charging.

## Cost note
Network Firewall: $0.395/hour per firewall endpoint + $0.065/GB
processed. A short lab session is a few dollars — destroy promptly.
Flow Logs and CloudWatch Logs are low-cost at lab volume.

## Networking concepts covered
Network Firewall, stateful vs stateless filtering, Security Groups,
NACLS, network segmentation, VPC Flow Logs, CloudWatch Logs Insights,
metric filters, alarms, incident triage from flow data.
