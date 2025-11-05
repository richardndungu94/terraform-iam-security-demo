output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app_server.id
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.app_server.public_ip
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket the instance can access"
  value       = aws_s3_bucket.app_data.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.app_data.arn
}

output "iam_role_name" {
  description = "Name of the IAM role attached to the instance"
  value       = aws_iam_role.ec2_s3_access_role.name
}

output "ssh_command" {
  description = "SSH command to connect (if SSH is enabled)"
  value       = var.enable_ssh ? "ssh -i ~/.ssh/your-key.pem ec2-user@${aws_instance.app_server.public_ip}" : "SSH disabled - use AWS Systems Manager Session Manager instead"
}

output "ssm_command" {
  description = "AWS Systems Manager Session Manager command (secure alternative to SSH)"
  value       = "aws ssm start-session --target ${aws_instance.app_server.id} --region ${var.aws_region}"
}

output "test_s3_access_command" {
  description = "Command to test S3 access from the instance"
  value       = "aws s3 ls s3://${aws_s3_bucket.app_data.id}/"
}
