# Validation and Evidence Checklist

Place screenshots in `evidence/screenshots/` and sanitized command outputs in `evidence/cli/`.

## Suggested screenshots

Use the AWS Console only for screenshots; do not include secret values or credentials.

1. `01-vpc-subnets.png` — VPC and four subnets with CIDRs/AZs.
2. `02-route-tables.png` — public default route to Internet Gateway and private route table.
3. `03-security-groups.png` — ALB inbound restricted to CloudFront prefix list; EC2 ingress from ALB SG.
4. `04-ec2-private-instances.png` — two EC2 instances, private subnet placement, no public IPv4.
5. `05-target-group-healthy.png` — both registered targets healthy.
6. `06-alb-listener-rules.png` — priority rule and default fixed response 403. Ensure header values are not visible.
7. `07-cloudfront-distribution.png` — distribution deployed and HTTPS domain.
8. `08-waf-managed-rules.png` — three AWS managed rule groups.
9. `09-waf-custom-rules.png` — rate-based rule and IP set reference; redact account/ARN details if desired.
10. `10-waf-logging.png` — logging destination and retention setting.
11. `11-cloudwatch-alarms.png` — three alarm names and states/history.
12. `12-sqli-block.png` — terminal showing sanitized SQLi test returned HTTP 403.
13. `13-xss-block.png` — terminal showing sanitized XSS test returned HTTP 403.
14. `14-cloudfront-success.png` — terminal showing CloudFront HTTP 200.
15. `15-origin-deny.png` — direct ALB connection timeout or listener default 403 verification, with host/account details redacted.

## Suggested CLI evidence files

- `vpc-and-subnets.txt`
- `security-groups.txt`
- `ec2-instances.txt`
- `target-health.txt`
- `alb-listener-rules-sanitized.txt`
- `cloudfront-status.txt`
- `waf-rules-sanitized.txt`
- `waf-logging-status.txt`
- `cloudwatch-alarms.txt`
- `attack-tests.txt`

## Evidence handling

- Remove access key IDs, secret keys, session tokens, passwords, origin header values, cookies, authorization headers, and private data.
- Redact AWS account ID and full resource ARNs for a public repository unless you intentionally want them public.
- Do not include raw WAF logs if they contain personal IP addresses or other identifying request data. Prefer sanitized summaries.
- Do not publish the CloudFront origin verification header value.
- Capture the final deployed state, not intermediate or failed configurations.
- For screenshots, crop to the relevant configuration and inspect the image before committing it.

## Claim discipline

Only claim what the evidence demonstrates:
- SQLi and XSS blocking were tested and verified.
- Rate limiting and IP filtering were configured, but no controlled live block test was performed for either.
- CloudFront viewer HTTPS was verified. CloudFront-to-ALB transport is HTTP in this implementation.
- Alarm state transitions were verified, but SNS notifications were not configured.
