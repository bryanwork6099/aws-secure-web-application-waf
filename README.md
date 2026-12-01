# AWS Secure Web Application Architecture with WAF and Attack Protection

A cloud security portfolio project demonstrating a layered AWS web application architecture with edge protection, origin access restrictions, private compute, and centralized security monitoring.

> **Status:** Core deployment and security validation completed. Documentation and evidence capture are in progress.

## Architecture

```text
Internet
   |
   | HTTPS
   v
Amazon CloudFront + AWS WAF (Global / us-east-1 control plane)
   |  - AWS managed protections: Common, SQLi, Known Bad Inputs
   |  - IP set block rule
   |  - Per-IP rate-based rule
   |  - WAF request logging and CloudWatch metrics/alarms
   |
   | HTTP origin connection (current implementation)
   | CloudFront origin custom verification header
   v
Application Load Balancer (public subnets)
   |  - Security group allows TCP/80 only from CloudFront origin-facing
   |    managed prefix list
   |  - Listener forwards only when custom origin header matches
   |  - Default listener action returns HTTP 403
   v
Private EC2 application instances (Nginx)
   |  - No public IPv4 addresses
   |  - Instance security group accepts HTTP only from ALB security group
   v
VPC private subnets
```

## AWS services

- Amazon VPC, public/private subnets, route tables, and Internet Gateway
- Application Load Balancer and EC2 (Amazon Linux 2023 / Nginx)
- Amazon CloudFront
- AWS WAFv2 (CloudFront scope)
- Amazon CloudWatch Logs, metrics, and alarms
- AWS Shield Standard (included with CloudFront)

## Security controls demonstrated

| Control | Implementation / evidence |
|---|---|
| Edge filtering | AWS WAF managed rule groups |
| SQL injection protection | AWSManagedRulesSQLiRuleSet; test request returned HTTP 403 |
| XSS protection | AWSManagedRulesCommonRuleSet; test request returned HTTP 403 |
| Known bad inputs | AWSManagedRulesKnownBadInputsRuleSet |
| Rate limiting | Per-IP rate-based rule, threshold 100 requests / 5-minute evaluation window |
| IP filtering | WAF IP set and blocking rule configured |
| Origin network restriction | ALB security group allows TCP/80 from CloudFront origin-facing managed prefix list only |
| Origin request verification | CloudFront custom origin header matched by ALB listener rule |
| Default-deny listener behavior | ALB listener default action returns HTTP 403 |
| Private compute | EC2 instances have no public IP; instance ingress is from ALB security group |
| Security logging | WAF logs delivered to CloudWatch Logs with 14-day retention |
| Detection and alerting | CloudWatch metric alarms for blocked requests, SQLi, and XSS |

## Deployment summary

- AWS application region: `ap-southeast-1` (Singapore)
- AWS WAF CloudFront scope/control plane region: `us-east-1`
- VPC CIDR: `10.0.0.0/16`
- Public subnets: `10.0.1.0/24`, `10.0.2.0/24`
- Private subnets: `10.0.11.0/24`, `10.0.12.0/24`
- Application instances: two private EC2 instances
- ALB listener: HTTP/80
- CloudFront viewer endpoint: HTTPS using the default CloudFront certificate

## Validation highlights

- CloudFront endpoint returned `HTTP/1.1 200 OK`.
- SQL injection test request was blocked with HTTP 403 and appeared in WAF sampled requests/logs.
- XSS test request was blocked with HTTP 403 and appeared in WAF sampled requests/logs.
- CloudWatch metrics registered blocked requests.
- The three CloudWatch alarms entered `ALARM` after the SQLi/XSS test traffic, confirming metric-to-alarm behavior.
- Direct ALB access from the test client timed out after the ALB security group was restricted to the CloudFront managed prefix list.
- ALB listener rules were verified to contain the replacement origin-header rule and a default HTTP 403 action. The previously exposed rule was removed.

## Important design limitations

1. **CloudFront-to-ALB traffic currently uses HTTP, not HTTPS.** Viewer-to-CloudFront traffic is HTTPS, but the origin connection is HTTP. End-to-end TLS would require a custom domain and an ACM certificate in `ap-southeast-1` for the ALB origin, plus a CloudFront origin protocol update.
2. The IP set contains `203.0.113.10/32`, a documentation-only TEST-NET address. It demonstrates IP-set configuration but is not a live public client IP block test.
3. The rate-based rule is configured and monitored, but a high-volume live test was intentionally avoided to prevent blocking the administrator's own public IP.
4. CloudWatch alarms were created without SNS notification actions. Alarm state changes are visible in CloudWatch, but email/SMS notifications are not configured.
5. The project uses a default CloudFront certificate and does not use a custom domain.

## Repository layout

```text
.
├── README.md
├── docs/
│   ├── architecture.md
│   ├── security-controls.md
│   └── validation-and-evidence.md
├── evidence/
│   ├── screenshots/
│   └── cli/
└── scripts/
    └── collect-evidence.ps1
```

## Evidence

Screenshots and sanitized CLI outputs will be added under `evidence/`. See [Validation and Evidence](docs/validation-and-evidence.md).

## Security note

Never commit AWS access keys, secret access keys, session tokens, passwords, private keys, origin verification header values, unredacted account identifiers, or sensitive request/log data. Use placeholders in examples. Review every file before pushing to a public repository.
