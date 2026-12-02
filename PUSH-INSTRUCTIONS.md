# Push Instructions — aws-cloud-journey

Repo: https://github.com/srinivas62/aws-cloud-journey
Owner: srinivas62 — do not push until the old repos have been cleared (done: account had 0 repos after the fresh-start deletion).

## 1. Create the repo on GitHub

1. Go to https://github.com/new while signed in as srinivas62.
2. Repository name: `aws-cloud-journey`
3. Description: `My hands-on AWS learning log and labs — IAM, VPC, EC2, Terraform, networking`
4. Visibility: **Public**
5. Do **NOT** check "Add a README file", "Add .gitignore", or "Choose a license" — this folder already contains README.md, .gitignore, and LICENSE.
6. Click **Create repository**.

## 2. Push from this folder

```bash
cd ~/workspace/github-profile/aws-cloud-journey
git init
git add .
git commit -m "Initial commit: AWS Cloud Journey — 7 networking labs"
git branch -M main
git remote add origin https://github.com/srinivas62/aws-cloud-journey.git
git push -u origin main
```

> The repo is already live with Labs 01–06. To add Lab 07, commit and
> push from this folder instead:
> ```bash
> cd ~/workspace/github-profile/aws-cloud-journey
> git add 07-kubernetes-eks-networking README.md PUSH-INSTRUCTIONS.md
> git commit -m "Add Lab 07: Kubernetes / EKS networking"
> git push origin main
> ```

## 3. Verify

Open https://github.com/srinivas62/aws-cloud-journey and check:
- README renders with the labs index table.
- 7 lab folders are listed.
- No `.tfstate`, `.tfvars`, `.env`, or AWS keys were pushed.

## 4. After pushing

- Pin this repo on https://github.com/srinivas62 (Customize your pins).
- Run `terraform fmt` / `terraform validate` in each lab before the first `terraform apply` — Terraform was not installed on the build machine, so that step is still to do.
- Do not deploy a lab until you have set the billing alarms described in the main README.
