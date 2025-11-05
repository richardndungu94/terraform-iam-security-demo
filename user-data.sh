#!/bin/bash
# User data script for EC2 instance
# This script demonstrates using IAM role for S3 access (NO hardcoded credentials!)

set -e

# Update system
yum update -y

# Install AWS CLI v2 (if not already installed)
if ! command -v aws &> /dev/null; then
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    ./aws/install
    rm -rf aws awscliv2.zip
fi

# Create test script that uses IAM role to access S3
cat > /home/ec2-user/test-s3-access.sh << 'SCRIPT'
#!/bin/bash
# Test script to verify IAM role S3 access

BUCKET_NAME="${bucket_name}"

echo "=========================================="
echo "Testing IAM Role S3 Access"
echo "=========================================="
echo ""

# Verify IAM role is attached
echo "1. Checking IAM role credentials..."
ROLE=$(curl -s http://169.254.169.254/latest/meta-data/iam/security-credentials/)
if [ -z "$ROLE" ]; then
    echo "❌ ERROR: No IAM role attached to this instance!"
    exit 1
fi
echo "✅ IAM Role attached: $ROLE"
echo ""

# Test S3 access
echo "2. Testing S3 bucket access..."
echo "Bucket: $BUCKET_NAME"
echo ""

# List bucket contents
echo "Listing bucket contents:"
if aws s3 ls "s3://$BUCKET_NAME" 2>/dev/null; then
    echo "✅ Successfully accessed S3 bucket!"
else
    echo "⚠️  Bucket is empty or access failed"
fi
echo ""

# Create a test file
echo "3. Creating test file..."
TEST_FILE="/tmp/test-$(date +%s).txt"
echo "This file was created by IAM role at $(date)" > "$TEST_FILE"

# Upload to S3
echo "4. Uploading test file to S3..."
if aws s3 cp "$TEST_FILE" "s3://$BUCKET_NAME/test-files/" --no-progress; then
    echo "✅ Successfully uploaded file to S3!"
else
    echo "❌ Failed to upload file"
    exit 1
fi
echo ""

# List again to verify
echo "5. Verifying upload..."
aws s3 ls "s3://$BUCKET_NAME/test-files/"
echo ""

# Download the file
echo "6. Downloading file from S3..."
if aws s3 cp "s3://$BUCKET_NAME/test-files/$(basename $TEST_FILE)" "/tmp/downloaded-$(basename $TEST_FILE)" --no-progress; then
    echo "✅ Successfully downloaded file from S3!"
else
    echo "❌ Failed to download file"
    exit 1
fi
echo ""

echo "=========================================="
echo "✅ All tests passed! IAM role is working correctly."
echo "=========================================="
echo ""
echo "Key Points:"
echo "- No AWS credentials hardcoded"
echo "- Using IAM instance profile for authentication"
echo "- Least-privilege access (only to specific bucket)"
echo "- All communication over HTTPS (enforced by policy)"
SCRIPT

chmod +x /home/ec2-user/test-s3-access.sh
chown ec2-user:ec2-user /home/ec2-user/test-s3-access.sh

# Run the test automatically
su - ec2-user -c "/home/ec2-user/test-s3-access.sh" > /var/log/s3-access-test.log 2>&1

echo "User data script completed successfully" > /var/log/user-data-status.log
