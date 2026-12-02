#!/usr/bin/env bash
# Lab 07 check script — read-only kubectl checks for EKS networking.
# Run from the lab folder after `terraform apply` and `kubectl apply -f manifests/`:
#   bash scripts/check-eks-networking.sh
# Exits 0 if all checks pass, 1 otherwise. It creates or changes nothing.
set -u

PASS=0
FAIL=0

check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then
    echo "PASS: $name"
    PASS=$((PASS + 1))
  else
    echo "FAIL: $name"
    FAIL=$((FAIL + 1))
  fi
}

echo "== Lab 07 — EKS networking checks =="

check "kubectl is configured (nodes respond)" kubectl get nodes
check "2 nodes are Ready" bash -c 'test "$(kubectl get nodes --no-headers | grep -c " Ready ")" -ge 2'
check "VPC CNI pods (aws-node) are Running" bash -c 'kubectl get pods -n kube-system -l k8s-app=aws-node --no-headers | grep -q " Running"'
check "CoreDNS pods are Running" bash -c 'kubectl get pods -n kube-system -l k8s-app=kube-dns --no-headers | grep -q " Running"'
check "web Deployment has 2 available replicas" bash -c 'test "$(kubectl get deployment web -o jsonpath="{.status.availableReplicas}")" = "2"'
check "web Service exists" kubectl get svc web
check "web Ingress exists" kubectl get ingress web
check "Ingress has an ALB address" bash -c 'test -n "$(kubectl get ingress web -o jsonpath="{.status.loadBalancer.ingress[0].hostname}")"'
check "web NetworkPolicy exists" kubectl get networkpolicy web-deny-all
check "web pods have VPC IPs (10.50.x.x)" bash -c 'kubectl get pods -l app=web -o jsonpath="{.items[*].status.podIP}" | grep -q "10\.50\."'

echo ""
echo "PASS: $PASS  FAIL: $FAIL"
if [ "$FAIL" -gt 0 ]; then
  echo "Some checks failed — see the Troubleshooting section in README.md."
  exit 1
fi
echo "All checks passed."
