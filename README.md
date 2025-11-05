
# IAM Security Best Practices with Terraform

![Terraform](https://img.shields.io/badge/Terraform-1.3+-623CE4?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazon-aws)
![Security](https://img.shields.io/badge/Security-Hardened-green)
![License](https://img.shields.io/badge/License-MIT-blue)

> A production-ready Terraform project demonstrating IAM security best practices, least-privilege access, and secure EC2-to-S3 communication **without hardcoded credentials**.

## Table of Contents

- [Overview](#overview)
- [Security Problems This Project Solves](#security-problems-this-project-solves)
- [Architecture](#architecture)
- [Security Features](#security-features)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [What Gets Deployed](#what-gets-deployed)
- [Security Best Practices Implemented](#security-best-practices-implemented)
- [Testing IAM Access](#testing-iam-access)
- [Common Security Pitfalls Avoided](#common-security-pitfalls-avoided)
- [Security Scanning](#security-scanning)
- [Cost Estimate](#cost-estimate)
- [Cleanup](#cleanup)
- [Learning Outcomes](#learning-outcomes)

---

## Overview

This project demonstrates **secure AWS IAM configuration** using Infrastructure as Code (Terraform). It showcases how to:

- ✅ Use IAM roles instead of hardcoded credentials
- ✅ Implement least-privilege access policies
- ✅ Secure EC2-to-S3 communication
- ✅ Enable security monitoring and logging
- ✅ Follow AWS security best practices

**Perfect for:** Cloud security engineers, DevSecOps practitioners, and anyone preparing for AWS security certifications.

---

##  Security Problems This Project Solves

###  **Common Insecure Practices:**

| Insecure Practice | Security Risk | Business Impact |
|------------------|---------------|-----------------|
| Hardcoded AWS credentials in code | Credentials leaked in Git history | Data breach, unauthorized access |
| `0.0.0.0/0` SSH access | Anyone can attempt SSH attacks | Server compromise |
| No encryption at rest | Data readable if disk stolen | Compliance violation, data exposure |
| Overly broad IAM permissions | Lateral movement after breach | Full account compromise |
| No access logging | Cannot detect/investigate attacks | Compliance failure, blind to threats |
| HTTP (not HTTPS) for S3 | Man-in-the-middle attacks | Data interception |

### ✅ **How This Project Addresses Them:**

1. **IAM Roles** - No credentials in code, temporary tokens only
2. **Least-Privilege Policies** - Access only to specific S3 bucket
3. **Network Security** - Restricted SSH from admin IP only
4. **Encryption Everywhere** - EBS and S3 encryption enabled
5. **Audit Logging** - S3 access logs for forensics
6. **HTTPS Enforcement** - Policy denies non-HTTPS requests
7. **IMDSv2** - Protects against SSRF attacks

---

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                      AWS Cloud                          │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │ EC2 Instance (Amazon Linux 2023)                 │  │
│  │                                                  │  │
│  │  ┌────────────────────────────────────────────┐ │  │
│  │  │ IAM Instance Profile                       │ │  │
│  │  │  ↓                                          │ │  │
│  │  │ IAM Role: ec2-s3-access-role               │ │  │
│  │  │  ↓                                          │ │  │
│  │  │ Policy: Least-privilege S3 access          │ │  │
│  │  └────────────────────────────────────────────┘ │  │
│  │                                                  │  │
│  │  [Uses temporary credentials from role]         │  │
│  │                                                  │  │
│  └─────────────┬────────────────────────────────────┘  │
│                │                                        │
│                │ HTTPS only                             │
│                ↓                                        │
│  ┌──────────────────────────────────────────────────┐  │
│  │ S3 Bucket: app-data                             │  │
│  │  - Versioning enabled                            │  │
│  │  - Encryption at rest (AES-256)                  │  │
│  │  - Public access blocked                         │  │
│  │  - Access logging enabled                        │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │ S3 Bucket: logs                                  │  │
│  │  - Stores access logs                            │  │
│  │  - Public access blocked                         │  │
│  └──────────────────────────────────────────────────┘  │
│                                                         │
└─────────────────────────────────────────────────────────┘

Admin (Your IP only) ──SSH──> EC2 (if enabled)
                      ──SSM──> EC2 (preferred)
```

---

## Security Features

### 1. **IAM Security**
- ✅ IAM roles with least-privilege access
- ✅ No hardcoded credentials anywhere
- ✅ Instance profile for automatic credential rotation
- ✅ Policy enforces HTTPS-only access
- ✅ Explicit deny for insecure transport

### 2. **Network Security**
- ✅ Security group restricts SSH to admin IP only
- ✅ No unnecessary ports exposed
- ✅ Egress limited to required services
- ✅ IMDSv2 enforced (prevents SSRF attacks)

### 3. **Data Security**
- ✅ S3 bucket encryption at rest (AES-256)
- ✅ EBS volume encryption enabled
- ✅ S3 versioning for data recovery
- ✅ Public access completely blocked

### 4. **Monitoring & Logging**
- ✅ S3 access logging enabled
- ✅ CloudWatch detailed monitoring
- ✅ User data execution logged
- ✅ Audit trail for compliance

### 5. **Additional Hardening**
- ✅ AWS Systems Manager Session Manager support (SSH alternative)
- ✅ Resource tagging for governance
- ✅ Input validation on variables
- ✅ S3 prefix list for efficient routing

---

## Prerequisites

- **Terraform** >= 1.3.0 ([Install](https://www.terraform.io/downloads))
- **AWS CLI** >= 2.0 ([Install](https://aws.amazon.com/cli/))
- **AWS Account** with appropriate permissions
- **tfsec** (optional, for security scanning) ([Install](https://github.com/aquasecurity/tfsec))

### AWS Permissions Required

Your AWS user/role needs these permissions:
- `ec2:*` (or specific EC2 permissions)
- `s3:*` (or specific S3 permissions)
- `iam:CreateRole`, `iam:CreatePolicy`, `iam:AttachRolePolicy`
- `iam:CreateInstanceProfile`

---

##  Quick Start

### 1. Clone and Setup

```bash
git clone https://github.com/yourusername/terraform-iam-security-demo.git
cd terraform-iam-security-demo

# Create your variables file
cp terraform.tfvars.example terraform.tfvars
```

### 2. Configure Your Variables

Edit `terraform.tfvars`:

```hcl
# Get your public IP
# Run: curl ifconfig.me

aws_region    = "eu-north-1"
admin_ip_cidr = "YOUR.PUBLIC.IP.ADDRESS/32"  # IMPORTANT: Use your actual IP!
owner         = "your-name"
enable_ssh    = true  # Set to false in production
```

### 3. Initialize and Deploy

```bash
# Initialize Terraform
terraform init

# Review the execution plan
terraform plan

# Deploy infrastructure
terraform apply
```

### 4. Verify Deployment

After deployment, Terraform outputs:

```
Outputs:

instance_id = "i-0abc123def456789"
instance_public_ip = "13.51.234.56"
s3_bucket_name = "iam-security-demo-data-abc12345"
iam_role_arn = "arn:aws:iam::123456789012:role/iam-security-demo-ec2-s3-access-role"
ssm_command = "aws ssm start-session --target i-0abc123def456789 --region eu-north-1"
```

---

##  What Gets Deployed

| Resource | Purpose | Security Feature |
|----------|---------|------------------|
| IAM Role | Grants EC2 permissions | No hardcoded credentials |
| IAM Policy | Least-privilege S3 access | Principle of least privilege |
| IAM Instance Profile | Attaches role to EC2 | Automatic credential rotation |
| EC2 Instance | Application server | Encrypted EBS, IMDSv2 |
| Security Group | Network firewall | Restricted ingress/egress |
| S3 Bucket (data) | Application storage | Encrypted, versioned, logged |
| S3 Bucket (logs) | Audit logs | Private, immutable records |

**Total Resources:** 15+ AWS resources  
**Deployment Time:** ~2-3 minutes

---

##  Security Best Practices Implemented

### 1. **No Hardcoded Credentials**

❌ **Insecure (DON'T DO THIS):**
```bash
# Hardcoded in user-data
aws configure set aws_access_key_id AKIAIOSFODNN7EXAMPLE
aws configure set aws_secret_access_key wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY
```

✅ **Secure (This Project):**
```hcl
# IAM role automatically provides temporary credentials
resource "aws_iam_instance_profile" "ec2_profile" {
  role = aws_iam_role.ec2_s3_access_role.name
}
```

### 2. **Least-Privilege IAM Policy**

❌ **Insecure:**
```json
{
  "Effect": "Allow",
  "Action": "s3:*",
  "Resource": "*"
}
```

✅ **Secure:**
```json
{
  "Effect": "Allow",
  "Action": ["s3:GetObject", "s3:PutObject"],
  "Resource": "arn:aws:s3:::specific-bucket/*"
}
```

### 3. **HTTPS Enforcement**

```json
{
  "Effect": "Deny",
  "Action": "s3:*",
  "Condition": {
    "Bool": {"aws:SecureTransport": "false"}
  }
}
```

### 4. **Restricted Network Access**

```hcl
# Only from your IP, not 0.0.0.0/0
cidr_blocks = [var.admin_ip_cidr]  # e.g., "203.0.113.45/32"
```

### 5. **Defense in Depth**

Multiple security layers:
1. IAM policy (authorization)
2. S3 bucket policy (resource-based)
3. S3 encryption (data protection)
4. Security group (network filtering)
5. VPC (network isolation)
6. Logging (detection & response)

---

## 🧪 Testing IAM Access

### Option 1: SSH (if enabled)

```bash
# SSH into instance
ssh ec2-user@$(terraform output -raw instance_public_ip)

# Run the test script
./test-s3-access.sh

# Manual test
aws s3 ls s3://$(terraform output -raw s3_bucket_name)/
echo "Test from $(date)" > test.txt
aws s3 cp test.txt s3://$(terraform output -raw s3_bucket_name)/
```

### Option 2: AWS Systems Manager (recommended)

```bash
# Connect via SSM (no SSH key needed!)
aws ssm start-session --target $(terraform output -raw instance_id)

# Once connected, test S3 access
sh-4.2$ ./test-s3-access.sh
```

### Expected Output

```
==========================================
Testing IAM Role S3 Access
==========================================

1. Checking IAM role credentials...
✅ IAM Role attached: iam-security-demo-ec2-s3-access-role

2. Testing S3 bucket access...
Bucket: iam-security-demo-data-abc12345
✅ Successfully accessed S3 bucket!

3. Creating test file...
4. Uploading test file to S3...
✅ Successfully uploaded file to S3!

5. Verifying upload...
2024-01-15 10:30:45      256 test-files/test-1705315845.txt

6. Downloading file from S3...
✅ Successfully downloaded file from S3!

==========================================
✅ All tests passed! IAM role is working correctly.
==========================================
```

---

##  Common Security Pitfalls Avoided

| Pitfall | Why It's Dangerous | How We Prevent It |
|---------|-------------------|-------------------|
| **Hardcoded AWS keys** | Exposed in Git history, can't rotate | IAM roles with auto-rotation |
| **`AdministratorAccess` policy** | Over-privileged, violates least privilege | Custom policy with minimal permissions |
| **`0.0.0.0/0` SSH access** | Anyone can brute-force SSH | Restricted to admin IP only |
| **No encryption** | Data readable if stolen | S3 + EBS encryption |
| **IMDSv1** | Vulnerable to SSRF attacks | IMDSv2 enforced |
| **Public S3 buckets** | Data leaks, ransomware | Public access completely blocked |
| **No logging** | Can't detect breaches | S3 access logs enabled |
| **HTTP to S3** | MITM attacks possible | HTTPS enforced by policy |

---

## 🔎 Security Scanning

### Run Automated Security Scans

```bash
# Make script executable
chmod +x scripts/security-scan.sh

# Run all security checks
./scripts/security-scan.sh
```

### Manual Scanning with tfsec

```bash
# Install tfsec
brew install tfsec  # macOS
# or
curl -s https://raw.githubusercontent.com/aquasecurity/tfsec/master/scripts/install_linux.sh | bash

# Scan Terraform code
tfsec .

# Output format options
tfsec . --format json > tfsec-results.json
tfsec . --format junit > tfsec-results.xml
```

### What Gets Checked

- ✅ Encryption at rest
- ✅ Encryption in transit
- ✅ Public access restrictions
- ✅ Logging enabled
- ✅ IMDSv2 configuration
- ✅ Security group rules
- ✅ IAM policy permissions

---

## Cost Estimate

| Resource | Estimated Monthly Cost |
|----------|----------------------|
| t3.micro EC2 (on-demand) | ~$7.50 |
| S3 storage (1 GB) | ~$0.023 |
| S3 requests (minimal) | ~$0.01 |
| Data transfer (minimal) | ~$0.01 |
| **Total** | **~$7.54/month** |

**Cost Savings Tips:**
- Use t3.micro (free tier eligible)
- Stop instance when not testing: `aws ec2 stop-instances --instance-ids $(terraform output -raw instance_id)`
- Delete after testing: `terraform destroy`

---

## Cleanup

```bash
# Destroy all resources
terraform destroy

# Confirm with: yes
```

**Important:** This will delete:
- EC2 instance
- S3 buckets (including logs)
- IAM roles and policies
- Security groups

---

## Learning Outcomes

After completing this project, you'll understand:

### IAM Concepts
- ✅ IAM roles vs. users vs. groups
- ✅ Instance profiles and how they work
- ✅ Assume role policies (trust policies)
- ✅ Permission policies vs. resource policies
- ✅ Policy evaluation logic
- ✅ Least-privilege principle

### Security Best Practices
- ✅ Zero hardcoded credentials
- ✅ Encryption at rest and in transit
- ✅ Network segmentation
- ✅ Logging and monitoring
- ✅ Defense in depth
- ✅ Secure by default

### Terraform Skills
- ✅ Data sources
- ✅ Policy documents with `jsonencode()`
- ✅ Resource dependencies
- ✅ Output values
- ✅ Variable validation
- ✅ File functions (`templatefile`, `filemd5`)

### AWS Services
- ✅ EC2 instance profiles
- ✅ IAM roles and policies
- ✅ S3 bucket security features
- ✅ Security groups
- ✅ Systems Manager Session Manager
- ✅ CloudWatch monitoring

---

## Interview Talking Points

Use this project to demonstrate your security knowledge:

> "I built this Terraform project to showcase IAM security best practices. Instead of hardcoding AWS credentials, I used IAM roles with instance profiles for automatic credential rotation. I implemented least-privilege access using custom IAM policies that restrict the EC2 instance to only the specific S3 bucket it needs, and enforced HTTPS-only communication through a policy condition. I also enabled encryption at rest for both S3 and EBS, configured S3 access logging for audit trails, and enforced IMDSv2 to prevent SSRF attacks. The security groups follow the principle of least exposure, allowing SSH only from my admin IP, not 0.0.0.0/0. I validated the security posture using tfsec scanning before deployment."

---

##  Related Resources

- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [AWS Security Best Practices](https://aws.amazon.com/architecture/security-identity-compliance/)
- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [tfsec Documentation](https://aquasecurity.github.io/tfsec/)
- [OWASP Cloud Security](https://owasp.org/www-project-cloud-security/)

---

##  License

MIT License - See [LICENSE](LICENSE) file for details

---

