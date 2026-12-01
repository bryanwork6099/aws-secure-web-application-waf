### WAF and CloudWatch Monitoring Evidence

| File | Description |
|---|---|
| `waf-rules-sanitized.json` | WAF Web ACL default action and configured rule priorities |
| `waf-logging-sanitized.json` | WAF logging destination and redaction configuration |
| `cloudwatch-alarms-sanitized.json` | CloudWatch alarm metric and threshold configurations |
| `waf-log-retention.json` | CloudWatch WAF log group retention period (14 days) |

These files document the WAF security controls and monitoring configuration. Sensitive identifiers and account-specific values should be reviewed and redacted before public release.