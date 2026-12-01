# Sanitized evidence collection starter
# Run from a PowerShell session with AWS CLI configured.
# Review outputs before saving or committing. Do not collect credentials or secrets.

$ErrorActionPreference = "Stop"
$AWS_REGION = "ap-southeast-1"
$WAF_REGION = "us-east-1"
$OUT = Join-Path $PSScriptRoot "..\evidence\cli"
New-Item -ItemType Directory -Force -Path $OUT | Out-Null

# VPC and subnet inventory
aws ec2 describe-vpcs --filters "Name=tag:Name,Values=web-security-vpc" --region $AWS_REGION `
  --query "Vpcs[].{VpcId:VpcId,Cidr:CidrBlock,State:State}" --output table |
  Out-File (Join-Path $OUT "vpc.txt") -Encoding utf8

$VPC_ID = aws ec2 describe-vpcs --filters "Name=tag:Name,Values=web-security-vpc" --region $AWS_REGION `
  --query "Vpcs[0].VpcId" --output text

aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID" --region $AWS_REGION `
  --query "Subnets[].{SubnetId:SubnetId,Cidr:CidrBlock,AZ:AvailabilityZone,PublicIP:MapPublicIpOnLaunch}" --output table |
  Out-File (Join-Path $OUT "subnets.txt") -Encoding utf8

# EC2 inventory: do not include user data or instance metadata containing secrets
aws ec2 describe-instances --filters "Name=tag:Name,Values=web-security-app-*" --region $AWS_REGION `
  --query "Reservations[].Instances[].{InstanceId:InstanceId,State:State.Name,Type:InstanceType,PrivateIP:PrivateIpAddress,PublicIP:PublicIpAddress,SubnetId:SubnetId}" --output table |
  Out-File (Join-Path $OUT "private-ec2-instances.txt") -Encoding utf8

# Target health
$TG_ARN = aws elbv2 describe-target-groups --names "web-security-tg" --region $AWS_REGION `
  --query "TargetGroups[0].TargetGroupArn" --output text

aws elbv2 describe-target-health --target-group-arn $TG_ARN --region $AWS_REGION `
  --query "TargetHealthDescriptions[].{Instance:Target.Id,Port:Target.Port,State:TargetHealth.State,Reason:TargetHealth.Reason}" --output table |
  Out-File (Join-Path $OUT "target-health.txt") -Encoding utf8

# ALB listener rules: deliberately exclude Conditions, which contain the origin secret
$ALB_ARN = aws elbv2 describe-load-balancers --names "web-security-alb" --region $AWS_REGION `
  --query "LoadBalancers[0].LoadBalancerArn" --output text
$LISTENER_ARN = aws elbv2 describe-listeners --load-balancer-arn $ALB_ARN --region $AWS_REGION `
  --query "Listeners[0].ListenerArn" --output text
$RULES = aws elbv2 describe-rules --listener-arn $LISTENER_ARN --region $AWS_REGION --output json | ConvertFrom-Json

$RULES.Rules | ForEach-Object {
  [PSCustomObject]@{
    Priority = if ($_.IsDefault) { "Default" } else { $_.Priority }
    IsDefault = $_.IsDefault
    Action = $_.Actions[0].Type
    FixedResponseCode = $_.Actions[0].FixedResponseConfig.StatusCode
    # Do not export Conditions or header Values.
  }
} | Format-Table -AutoSize | Out-String |
  Out-File (Join-Path $OUT "alb-listener-rules-sanitized.txt") -Encoding utf8

# CloudFront status only
$DISTRIBUTION_ID = "EYMCIMMDGGRBV"
aws cloudfront get-distribution --id $DISTRIBUTION_ID `
  --query "Distribution.{Id:Id,Status:Status,Enabled:DistributionConfig.Enabled,Domain:DomainName}" --output table |
  Out-File (Join-Path $OUT "cloudfront-status.txt") -Encoding utf8

Write-Host "Evidence collection complete. Review every file and redact identifiers/IPs before publishing."
