# IAM Role for EC2 Instance
resource "aws_iam_role" "ec2_s3_access_role" {
  name               = "${var.project_name}-ec2-s3-access-role"
  description        = "Least-privilege role for EC2 to access specific S3 bucket"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "EC2 S3 Access Role"
  }
}

# Trust policy: Allow EC2 service to assume this role
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# Least-privilege IAM policy: Only access to specific S3 bucket
resource "aws_iam_policy" "s3_limited_access" {
  name        = "${var.project_name}-s3-limited-access"
  description = "Least-privilege policy for S3 access to specific bucket only"
  policy      = data.aws_iam_policy_document.s3_limited_access.json
}

# IAM Policy Document: Define exact permissions needed
data "aws_iam_policy_document" "s3_limited_access" {
  # Allow listing only our specific bucket
  statement {
    sid    = "AllowListSpecificBucket"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.app_data.arn
    ]
  }

  # Allow read/write to objects in our bucket only
  statement {
    sid    = "AllowReadWriteObjects"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    resources = [
      "${aws_s3_bucket.app_data.arn}/*"
    ]
  }

  # Deny access if not using HTTPS (security best practice)
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"
    actions = [
      "s3:*"
    ]
    resources = [
      aws_s3_bucket.app_data.arn,
      "${aws_s3_bucket.app_data.arn}/*"
    ]
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

# Attach the least-privilege policy to the role
resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.ec2_s3_access_role.name
  policy_arn = aws_iam_policy.s3_limited_access.arn
}

# Optional: Attach AWS managed policy for SSM (secure alternative to SSH)
resource "aws_iam_role_policy_attachment" "ssm_managed_instance" {
  role       = aws_iam_role.ec2_s3_access_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Create instance profile to attach role to EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-ec2-instance-profile"
  role = aws_iam_role.ec2_s3_access_role.name

  tags = {
    Name = "EC2 Instance Profile"
  }
}

# Output the IAM role ARN for reference
output "iam_role_arn" {
  description = "ARN of the IAM role attached to EC2"
  value       = aws_iam_role.ec2_s3_access_role.arn
}

output "iam_policy_arn" {
  description = "ARN of the least-privilege IAM policy"
  value       = aws_iam_policy.s3_limited_access.arn
}
