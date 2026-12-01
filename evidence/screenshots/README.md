# Screenshot Evidence

This directory contains visual evidence of the AWS Secure Web Application Architecture with WAF and Attack Protection project.

## Architecture and Infrastructure

| File | Description |
|---|---|
| `01-aws-architecture.png` | Overall AWS architecture and request flow |
| `02-cloudfront-distribution.png` | CloudFront distribution configuration and deployment status |
| `03-waf-security-rules.png` | AWS WAF managed rule groups, rate limiting, and IP blocking |
| `04-alb-listener-rules.png` | ALB listener forwarding rule and default HTTP 403 response |
| `05-private-ec2-instances.png` | Private EC2 application instances |
| `06-target-group-health.png` | Target group health status showing two healthy targets |

## Security Testing

| File | Description |
|---|---|
| `07-sqli-block-evidence.png` | AWS WAF SQL injection request blocking evidence |
| `08-xss-block-evidence.png` | AWS WAF cross-site scripting request blocking evidence |

## Monitoring and Logging

| File | Description |
|---|---|
| `09-cloudwatch-security-alarms.png` | CloudWatch alarms monitoring WAF blocked requests |
| `10-waf-logging-configuration.png` | AWS WAF logging configuration and CloudWatch Logs destination |

## Security and Privacy

Screenshots have been reviewed for sensitive information before publication. Account identifiers, credentials, origin verification secrets, and other sensitive values must not be exposed in public evidence.