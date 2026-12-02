#!/usr/bin/env python3
"""Lab 06 — verify a Terraform-provisioned VPC with Python (boto3).

Usage:
    python3 provision_vpc.py --vpc-id vpc-0123456789abcdef0 --region us-east-1
    python3 provision_vpc.py --mock        # no AWS credentials needed

The --mock mode uses the sample data in this repo so the script can be
run and reviewed anywhere. It does not claim to talk to a real VPC.
The live mode only reads (describe_*) — it creates nothing.
"""

import argparse
import json
import sys

MOCK_VPC = {
    "VpcId": "vpc-mock00000000000001",
    "CidrBlock": "10.40.0.0/16",
    "Subnets": [
        {"SubnetId": "subnet-mock-public", "CidrBlock": "10.40.1.0/24", "Tier": "public"},
        {"SubnetId": "subnet-mock-private", "CidrBlock": "10.40.11.0/24", "Tier": "private"},
    ],
    "SecurityGroups": [
        {"GroupId": "sg-mock-app", "GroupName": "lab06-app-sg"},
    ],
    "RouteTables": [
        {"RouteTableId": "rtb-mock-public", "Routes": ["10.40.0.0/16 local", "0.0.0.0/0 -> igw-mock"]},
    ],
}


def check_mock():
    """Verify the expected Lab 06 layout against the mock data."""
    checks = []
    vpc = MOCK_VPC
    checks.append(("VPC CIDR is 10.40.0.0/16", vpc["CidrBlock"] == "10.40.0.0/16"))
    checks.append(("Has a public subnet", any(s["Tier"] == "public" for s in vpc["Subnets"])))
    checks.append(("Has a private subnet", any(s["Tier"] == "private" for s in vpc["Subnets"])))
    checks.append(("Has an app Security Group", len(vpc["SecurityGroups"]) >= 1))
    checks.append(
        ("Public route table has a default route",
         any("0.0.0.0/0" in r for r in vpc["RouteTables"][0]["Routes"])),
    )
    return vpc, checks


def check_live(vpc_id, region):
    """Read-only check of a real VPC. Requires boto3 and AWS credentials."""
    try:
        import boto3
    except ImportError:
        print("boto3 is not installed. Run: pip install -r requirements.txt", file=sys.stderr)
        sys.exit(1)

    ec2 = boto3.client("ec2", region_name=region)
    vpc = ec2.describe_vpcs(VpcIds=[vpc_id])["Vpcs"][0]
    subnets = ec2.describe_subnets(Filters=[{"Name": "vpc-id", "Values": [vpc_id]}])["Subnets"]
    groups = ec2.describe_security_groups(Filters=[{"Name": "vpc-id", "Values": [vpc_id]}])["SecurityGroups"]

    data = {
        "VpcId": vpc["VpcId"],
        "CidrBlock": vpc["CidrBlock"],
        "Subnets": [
            {"SubnetId": s["SubnetId"], "CidrBlock": s["CidrBlock"]} for s in subnets
        ],
        "SecurityGroups": [
            {"GroupId": g["GroupId"], "GroupName": g["GroupName"]} for g in groups
        ],
    }
    checks = [
        ("VPC CIDR is 10.40.0.0/16", data["CidrBlock"] == "10.40.0.0/16"),
        ("Has at least 2 subnets", len(data["Subnets"]) >= 2),
        ("Has at least 1 Security Group", len(data["SecurityGroups"]) >= 1),
    ]
    return data, checks


def main():
    parser = argparse.ArgumentParser(description="Lab 06 VPC verification script")
    parser.add_argument("--vpc-id", help="VPC ID from terraform output")
    parser.add_argument("--region", default="us-east-1", help="AWS region")
    parser.add_argument("--mock", action="store_true", help="Run against mock data (no AWS needed)")
    args = parser.parse_args()

    if args.mock:
        data, checks = check_mock()
        mode = "mock"
    elif args.vpc_id:
        data, checks = check_live(args.vpc_id, args.region)
        mode = "live"
    else:
        parser.error("Provide --vpc-id for a live check, or --mock for the sample check.")

    print(f"Lab 06 VPC check ({mode} mode)")
    print(f"VPC: {data['VpcId']}  CIDR: {data['CidrBlock']}")
    for subnet in data["Subnets"]:
        print(f"  Subnet: {subnet['SubnetId']}  {subnet['CidrBlock']}")

    failed = 0
    for name, passed in checks:
        status = "PASS" if passed else "FAIL"
        if not passed:
            failed += 1
        print(f"  [{status}] {name}")

    with open("report.json", "w", encoding="utf-8") as f:
        json.dump({"mode": mode, "vpc": data, "checks": dict(checks)}, f, indent=2)
    print("Report written to report.json")

    if failed:
        print(f"{failed} check(s) FAILED")
        sys.exit(1)
    print("All checks passed.")


if __name__ == "__main__":
    main()
