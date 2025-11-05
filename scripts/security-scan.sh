#!/bin/bash
# Security scanning script for Terraform code
# Run this before committing code to catch security issues

set -e

echo "=========================================="
echo "Running Security Scans on Terraform Code"
echo "=========================================="
echo ""

# Check if tfsec is installed
if ! command -v tfsec &> /dev/null; then
    echo "❌ tfsec not found. Installing..."
    
    # Detect OS and install accordingly
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        curl -s https://raw.githubusercontent.com/aquasecurity/tfsec/master/scripts/install_linux.sh | bash
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        brew install tfsec
    else
        echo "Please install tfsec manually: https://github.com/aquasecurity/tfsec#installation"
        exit 1
    fi
fi

# Run tfsec scan
echo "1. Running tfsec scan..."
echo "----------------------------------------"
if tfsec . --format default --no-color; then
    echo "✅ No security issues found by tfsec!"
else
    echo "⚠️  Security issues detected. Please review above."
fi
echo ""

# Check if checkov is installed
if command -v checkov &> /dev/null; then
    echo "2. Running checkov scan..."
    echo "----------------------------------------"
    if checkov -d . --quiet --compact; then
        echo "✅ No security issues found by checkov!"
    else
        echo "⚠️  Security issues detected. Please review above."
    fi
    echo ""
else
    echo "ℹ️  checkov not installed (optional)"
    echo "   Install with: pip install checkov"
    echo ""
fi

# Check for common security misconfigurations
echo "3. Running custom security checks..."
echo "----------------------------------------"

# Check for hardcoded credentials
echo "Checking for hardcoded credentials..."
if grep -r -i -E "(aws_access_key|aws_secret_key|password|secret)" *.tf 2>/dev/null | grep -v "variable\|description\|output" ; then
    echo "❌ WARNING: Possible hardcoded credentials found!"
else
    echo "✅ No hardcoded credentials detected"
fi

# Check for 0.0.0.0/0 in security groups
echo "Checking for overly permissive security groups..."
if grep -r "0.0.0.0/0" *.tf 2>/dev/null | grep -v "egress\|description\|#" ; then
    echo "⚠️  WARNING: Found 0.0.0.0/0 in ingress rules (potential security risk)"
else
    echo "✅ No overly permissive ingress rules found"
fi

echo ""
echo "=========================================="
echo "Security scan completed!"
echo "=========================================="
