# Lab 07 — Kubernetes / EKS Networking

## Objective
Run a real workload on Amazon EKS inside a VPC you built yourself, and
learn how Kubernetes networking actually works on AWS: pod IPs from the
VPC, node Security Groups, Ingress through an ALB, and Network Policies
that segment pods from each other.

**This is a learning lab.** It is a hands-on exercise I built to practise
EKS networking, not a production cluster and not a claim about work I did
for an employer. The cluster, the manifests, and the troubleshooting steps
are lab re-creations of concepts I use as a Cloud Network Engineer.

## What you learn
- EKS cluster networking: control plane, managed node group, VPC CNI
- Pod networking and IP addressing — pods get real VPC IPs (VPC CNI)
- Public vs private subnets for nodes, and why nodes live in private subnets
- Security Groups for the cluster and for nodes (least privilege)
- IAM roles for EKS: cluster role, node role, and IRSA for the
  AWS Load Balancer Controller
- Ingress: AWS Load Balancer Controller creating an ALB, and how an
  Ingress maps to listeners, target groups, and pod endpoints
- Network Policies: default-deny, and allow-only-what-you-need between pods
- CoreDNS: how pods resolve service names and external DNS
- CloudWatch Container Insights: pod/node metrics and logs
- Troubleshooting pod networking with `kubectl`

## Architecture

```mermaid
flowchart TB
    Internet((Internet)) --> ALB[ALB - AWS Load Balancer Controller]
    ALB --> PrivA[Private subnet 10.50.11.0/24 - AZ-a]
    ALB --> PrivB[Private subnet 10.50.12.0/24 - AZ-b]
    PrivA --> NodeA[EKS node t3.small - pod IPs from VPC]
    PrivB --> NodeB[EKS node t3.small - pod IPs from VPC]
    NodeA --> Web[web Deployment - nginx]
    NodeB --> Web
    Web -. NetworkPolicy: only from ingress .-> Web
    NodeA -. CoreDNS / Container Insights .-> CW[CloudWatch]
```

```text
VPC 10.50.0.0/16 (us-east-1, 2 AZs)
├── Public  10.50.1.0/24 (us-east-1a)  -> 0.0.0.0/0 via IGW  (ALB subnets)
├── Public  10.50.2.0/24 (us-east-1b)  -> 0.0.0.0/0 via IGW  (ALB subnets)
├── Private 10.50.11.0/24 (us-east-1a) -> no internet route (NAT off) - EKS nodes
└── Private 10.50.12.0/24 (us-east-1b) -> no internet route (NAT off) - EKS nodes

EKS control plane (managed by AWS, version 1.30)
  - endpoint_public_access = true (so kubectl works from your laptop)
  - endpoint_private_access = true
  - cluster logging: api, audit, authenticator, controllerManager, scheduler
  - add-ons: vpc-cni, coredns, kube-proxy, amazon-cloudwatch-observability

Node group: 2 x t3.small, managed, in the private subnets
  - node IAM role: AmazonEKSWorkerNodePolicy, AmazonEKS_CNI_Policy,
    AmazonEC2ContainerRegistryReadOnly
  - node Security Group: only from the cluster SG, and node-to-node

Ingress: AWS Load Balancer Controller (IRSA role)
  - Ingress -> ALB in the public subnets -> target group -> pods (NodePort)
```

## Prerequisites
- Labs 01 and 05 completed (or at least comfortable with VPCs, subnets,
  Security Groups, and ALBs). This lab reuses the same VPC shape as Lab 01
  with a new CIDR (`10.50.0.0/16`) so it does not clash with it.
- An AWS account (I use one with $200 in credits — see Cost note below)
- Terraform >= 1.5, AWS CLI v2, `kubectl`
- AWS region: `us-east-1`
- **Set billing alarms at $10 / $25 / $50 first.** Do not deploy this lab
  without them. See the main README's Cost guardrails.
- `eksctl` is **not** required. Everything is Terraform + `kubectl`.
  If you prefer `eksctl`, it can create the same cluster, but the Terraform
  in this lab is the source of truth — do not mix the two on the same cluster.

## Steps

### 1. Deploy the infrastructure
```bash
terraform init
terraform plan   # read the plan: VPC, EKS cluster, node group, IAM roles
terraform apply
```

### 2. Connect kubectl
```bash
aws eks update-kubeconfig --region us-east-1 --name lab07-eks
kubectl get nodes
kubectl get pods -A
```
You should see 2 nodes `Ready`, in the private subnets, and the
`aws-node` (VPC CNI), `coredns`, and `kube-proxy` pods `Running`.

Check pod IPs are real VPC IPs:
```bash
kubectl get pods -A -o wide
# pod IPs should be in 10.50.11.0/24 and 10.50.12.0/24
```

### 3. Install the AWS Load Balancer Controller
The Terraform creates the IRSA role for it (see `outputs.tf` for the role
ARN). Install the controller with Helm — the role is referenced by the
ServiceAccount annotation, not by a long-lived key:
```bash
helm repo add eks https://aws.github.io/eks-charts
helm repo update
helm install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system \
  --set clusterName=lab07-eks \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller
kubectl get deployment -n kube-system aws-load-balancer-controller
```
> The Terraform policy attached to the IRSA role is a **lab-scoped**
> policy covering the `ec2`, `elasticloadbalancing`, `acm`, `iam`,
> `cognito-idp`, `waf-regional`, `wafv2`, `shield`, `tag`, and
> `cognito` actions the controller needs for an HTTP ALB. For a
> production cluster, replace it with the official policy from the
> AWS Load Balancer Controller documentation.

### 4. Deploy the sample app
```bash
kubectl apply -f manifests/deployment.yaml
kubectl apply -f manifests/service.yaml
kubectl get pods -l app=web
kubectl get svc web
```

### 5. Expose it with Ingress (ALB)
```bash
kubectl apply -f manifests/ingress.yaml
kubectl get ingress web
# Wait a minute, then copy the ALB DNS name from the ADDRESS column
curl http://<alb-dns-name>/
```
You should get the nginx welcome page, served by a pod in a private
subnet, through an ALB in the public subnets. That path is:
Internet -> ALB (public) -> target group -> NodePort -> pod (private).

### 6. Apply Network Policies
```bash
kubectl apply -f manifests/network-policy.yaml
kubectl get networkpolicy
```
The policy is default-deny for the `web` pods, with an explicit allow
for traffic from the Ingress / ALB path and for DNS (port 53) so CoreDNS
still works. Test it:
```bash
# From a test pod in the same namespace, curling web should fail
# (blocked by the policy); via the ALB it should still work.
kubectl run tmp --rm -it --image=busybox -- sh
# inside the pod: wget -qO- --timeout=3 http://web/ ; echo $?
```
> Network Policies only work if the CNI enforces them. The AWS VPC CNI
> enforces Network Policies natively (no Calico install needed for this
> lab). If you want Calico instead, install it and keep the same
> manifests — the policy YAML is standard Kubernetes.

### 7. Observe it
```bash
kubectl get pods -A
kubectl describe pod -l app=web
kubectl logs -l app=web --tail=20
# In the AWS Console: CloudWatch > Container Insights > lab07-eks
# for pod/node CPU, memory, and network metrics.
```
Run the included check script — it runs the read-only checks above and
reports pass/fail:
```bash
bash scripts/check-eks-networking.sh
```

## Cleanup
```bash
kubectl delete -f manifests/ingress.yaml
kubectl delete -f manifests/service.yaml
kubectl delete -f manifests/deployment.yaml
kubectl delete -f manifests/network-policy.yaml
terraform destroy
```
**Destroy in the same session.** Delete the Ingress first — the ALB it
created is a separate billable resource, and `terraform destroy` can hang
if the ALB still exists. Then run `terraform destroy` and confirm the
EKS cluster, node group, VPC, and ALB are all gone in the Console.

## Cost note
**This is the most expensive lab in the repo. Read this before you apply.**
- EKS control plane: **~$0.10/hour (~$73/month if left on)**. It is
  charged from the moment the cluster exists, whether you use it or not.
- Nodes: 2 x t3.small, ~$0.02/hour each while running.
- ALB: ~$0.0225/hour + data, while the Ingress exists.
- **Estimated $3–$5 for a 2–3 hour lab if you destroy promptly.**
  If you leave it running overnight, expect ~$3–$4 per day; a week is
  ~$25+ and will eat your $200 credits fast.
- NAT Gateway is **OFF by default** (`enable_nat_gateway = false`).
  Nodes in private subnets pull images via VPC endpoints where possible;
  if a pod image pull fails without NAT, enable NAT for the demo only,
  then destroy it — another ~$32–36/month pro-rated.
- Set billing alarms at **$10 / $25 / $50** before you start, deploy,
  screenshot, and `terraform destroy` in one session. Never leave this
  cluster running.

## Networking concepts covered
EKS control plane and managed node groups, VPC CNI and pod IP addressing,
public/private subnets for Kubernetes, Security Groups for clusters and
nodes, IAM roles for EKS and IRSA, AWS Load Balancer Controller and ALB
Ingress, target groups and NodePort, Network Policies and default-deny
segmentation, CoreDNS and service discovery, CloudWatch Container
Insights, kubectl troubleshooting (`get`, `describe`, `logs`, `exec`).

## Troubleshooting
- `kubectl get nodes` shows `NotReady`: check the node Security Group
  allows the cluster SG, and that the node IAM role has the three managed
  policies in `main.tf`.
- Pods stuck in `Pending`: `kubectl describe pod <name>` — usually no
  node capacity (check the node group desired size) or no pod IP
  available (check the subnet's free IPs; VPC CNI uses one IP per pod).
- Pods stuck in `ImagePullBackOff` in a private subnet with NAT off:
  the node cannot reach ECR / the internet. Enable NAT for the demo,
  or pre-pull the image, then destroy NAT.
- Ingress has no ADDRESS: the Load Balancer Controller pod is not
  running — `kubectl get pods -n kube-system`, check the IRSA role ARN
  on its ServiceAccount, and check the controller logs.
- `curl` to the ALB times out: check the ALB Security Group allows
  port 80 from `0.0.0.0/0`, the target group health checks pass, and the
  pods are `Ready` (the Deployment has a readiness probe on `/`).
- `curl` from a test pod fails after applying the NetworkPolicy: that is
  the policy working — only the ALB path is allowed. Check
  `kubectl describe networkpolicy web-deny-all` to see the rules.
- `terraform destroy` hangs: delete the Ingress / ALB first (see
  Cleanup), then retry. Check the Console for leftover load balancers.
