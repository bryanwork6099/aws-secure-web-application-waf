# Security Controls

## AWS WAF

The CloudFront-scoped Web ACL includes:

- `AWSManagedRulesCommonRuleSet`
- `AWSManagedRulesSQLiRuleSet`
- `AWSManagedRulesKnownBadInputsRuleSet`
- `RateLimitPerIP`: block when a source IP exceeds 100 requests within a 300-second evaluation window (AWS rate-based rules are approximate).
- `BlockListedIPs`: block requests matching the configured IP set.

The Web ACL default action is Allow; matching blocking rules terminate and block the request.

### IP set test limitation

The configured address `203.0.113.10/32` is reserved for documentation (TEST-NET-3). It is suitable as a placeholder/configuration example, not as a real public client address for an end-to-end block test.

### Rate-limit test limitation

The rate rule was configured and its CloudWatch metric enabled. A deliberate burst test was not performed to avoid accidentally rate-limiting the administrator's current public IP.

## WAF logging and monitoring

- CloudWatch Logs group: `aws-waf-logs-web-security`
- Region: `us-east-1`
- Retention: 14 days
- Logging configuration: enabled for the Web ACL
- CloudWatch namespace: `AWS/WAFV2`

Alarms:
- `WebSecurity-High-BlockedRequests`
- `WebSecurity-SQLi-Detected`
- `WebSecurity-XSS-Detected`

Each alarm evaluates the `BlockedRequests` metric using a 60-second period and a threshold greater than zero. No SNS notification action is attached.

## Attack validation

Controlled test requests were sent through CloudFront:

- SQLi-style query argument: returned HTTP 403; WAF SQLi rule group logged a block.
- XSS-style query argument: returned HTTP 403; WAF Common Rule Set logged a block.

Only non-destructive test strings were used. No real exploitation or load testing was performed.

## Origin protection

Two independent controls restrict origin access:

1. ALB security group network filtering permits HTTP only from the CloudFront origin-facing managed prefix list.
2. ALB listener rule requires the custom origin verification header. The listener default action is HTTP 403.

The origin header value must be treated as a credential. Do not put it in source control, screenshots, shell transcripts, or public issue comments. Rotate it if exposed.
