# AWS Secure Web Application Architecture with WAF and Attack Protection

A cloud security portfolio project demonstrating a layered AWS web application architecture using **Amazon CloudFront, AWS WAF, Application Load Balancer, private EC2 instances, and Amazon CloudWatch**.

The project focuses on implementing defense in depth, restricting origin access, protecting against common web attacks, isolating application workloads, and centralizing security monitoring.

**Project Status:** Core deployment, security validation, documentation, and evidence collection completed.

**Repository:** [GitHub – AWS Secure Web Application](https://github.com/bryanwork6099/aws-secure-web-application-waf)

---

## 1. Project Architecture

The architecture uses multiple security layers to protect a web application from internet-based threats while restricting direct access to the backend infrastructure.

```mermaid
flowchart TB
    USER["Internet Users"]
    CF["Amazon CloudFront<br/>HTTPS Viewer Endpoint"]
    WAF["AWS WAF<br/>Managed Rules and Custom Protections"]

    USER -->|"HTTPS"| CF
    WAF -.->|"Inspects incoming requests"| CF

    CF -->|"HTTP Origin Connection<br/>Custom Verification Header"| ALB

    subgraph VPC["AWS VPC - 10.0.0.0/16"]
        subgraph PUBLIC["Public Subnets"]
            ALB["Application Load Balancer<br/>HTTP :80<br/>Default Response: 403"]
        end

        subgraph PRIVATE["Private Subnets"]
            TG["Application Target Group"]
            EC2A["Private EC2 Instance A<br/>Nginx"]
            EC2B["Private EC2 Instance B<br/>Nginx"]
        end

        ALB -->|"Verified Requests"| TG
        TG --> EC2A
        TG --> EC2B
    end

    subgraph MONITORING["Security Monitoring"]
        LOG["Amazon CloudWatch Logs<br/>WAF Request Logs"]
        CW["Amazon CloudWatch Alarms<br/>Blocked Request Metrics"]
    end

    WAF -.-> LOG
    WAF -.-> CW
```

### Request Flow

1. Internet users access the application through the CloudFront HTTPS endpoint.
2. AWS WAF evaluates incoming requests using managed rule groups and custom security rules.
3. CloudFront forwards permitted requests to the internet-facing Application Load Balancer.
4. The ALB security group restricts inbound HTTP traffic to the AWS CloudFront origin-facing managed prefix list.
5. The ALB listener checks a custom origin verification header before forwarding requests.
6. Requests that do not match the listener condition receive an HTTP 403 response.
7. Verified requests are forwarded to the application target group.
8. The target group distributes traffic to two private EC2 instances running Nginx.

WAF request logs and blocked-request metrics are sent to CloudWatch for security monitoring.

**Transport encryption:** HTTPS is used between internet users and CloudFront. The current CloudFront-to-ALB origin connection uses HTTP. This is documented as a known design limitation.

---

## 2. AWS Services and Technologies

| Service | Purpose |
|---|---|
| Amazon VPC | Isolated network environment |
| Public and Private Subnets | Network segmentation |
| Internet Gateway | Internet connectivity for public resources |
| Application Load Balancer | Application traffic distribution |
| Amazon EC2 | Private application compute instances |
| Amazon Linux 2023 | EC2 operating system |
| Nginx | Web server |
| Amazon CloudFront | Content delivery and edge entry point |
| AWS WAFv2 | Web application firewall and attack protection |
| Amazon CloudWatch Logs | Centralized WAF request logging |
| Amazon CloudWatch | Security metrics and alarms |
| AWS Shield Standard | Automatically included DDoS protection for supported AWS services |

**Tools:** AWS Management Console, AWS CLI, Windows PowerShell, Git, and GitHub.

---

## 3. Security Controls Implemented

| Security Control | Implementation |
|---|---|
| Edge Protection | AWS WAF associated with CloudFront |
| Common Web Attack Protection | AWS Managed Common Rule Set |
| SQL Injection Protection | AWS Managed SQLi Rule Set |
| Known Malicious Input Protection | AWS Managed Known Bad Inputs Rule Set |
| Rate-Based Protection | Per-IP rate-based rule with a limit of 100 requests over a 300-second evaluation window |
| IP-Based Filtering | AWS WAF IP set and blocking rule |
| Origin Network Restriction | ALB security group allows TCP/80 only from the CloudFront origin-facing managed prefix list |
| Origin Request Verification | CloudFront custom origin header validated by an ALB listener rule |
| Default-Deny Listener Behavior | Unmatched ALB requests receive HTTP 403 |
| Private Compute | Two EC2 instances without public IPv4 addresses |
| Instance-Level Protection | EC2 security group allows HTTP only from the ALB security group |
| Security Logging | WAF logs delivered to CloudWatch Logs |
| Log Retention | 14-day retention period |
| Security Monitoring | CloudWatch alarms monitoring WAF blocked-request metrics |

### Network Security Design

- Application Load Balancer deployed in public subnets.
- Application EC2 instances deployed in private subnets across two Availability Zones.
- No public IPv4 addresses assigned to application instances.
- No direct SSH access permitted through the application security group.
- Backend HTTP access restricted to the ALB security group.
- ALB inbound traffic restricted to the CloudFront origin-facing managed prefix list.
- ALB listener uses a custom origin verification header condition.
- Unmatched listener requests receive a fixed HTTP 403 response.

The origin verification secret is intentionally excluded from this repository.

---

## 4. Security Validation and Testing

Security controls were validated through application requests, AWS CLI inspection, WAF sampled requests, and CloudWatch monitoring.

| Test | Expected Result | Observed Result |
|---|---|---|
| Normal CloudFront application access | HTTP 200 | Passed |
| SQL Injection test | HTTP 403 | Passed |
| Cross-Site Scripting test | HTTP 403 | Passed |
| WAF sampled request inspection | Blocked request visible | Passed |
| WAF logging | Logs delivered to CloudWatch Logs | Configured and verified |
| CloudWatch blocked-request metrics | Metrics register blocked traffic | Passed |
| CloudWatch alarm behavior | Alarm enters ALARM after blocked traffic | Passed |
| Direct ALB access from test client | Access restricted | Connection timed out |
| ALB default listener action | HTTP 403 | Verified |
| Private EC2 deployment | No public IPv4 addresses | Verified |
| Target group health | Both targets healthy | Verified |

### Attack Protection Results

**SQL Injection**

- Tested SQL injection-style request traffic through CloudFront.
- AWS WAF blocked the request with HTTP 403.
- WAF sampled requests and logs confirmed the SQL injection detection rule.

**Cross-Site Scripting (XSS)**

- Tested XSS-style request traffic through CloudFront.
- AWS WAF blocked the request with HTTP 403.
- WAF sampled requests and logs confirmed the cross-site scripting detection rule.

### Monitoring Results

Three CloudWatch alarms were created:

- `WebSecurity-High-BlockedRequests`
- `WebSecurity-SQLi-Detected`
- `WebSecurity-XSS-Detected`

All three alarms monitor the same generic `AWS/WAFV2` `BlockedRequests` metric. They entered ALARM after the SQLi/XSS test traffic, demonstrating metric-to-alarm behavior. They are not independent rule-specific SQLi or XSS detection metrics.

---

## 5. Deployment Summary

| Configuration | Value |
|---|---|
| Application Region | `ap-southeast-1` (Singapore) |
| WAF CloudFront Scope Region | `us-east-1` |
| VPC CIDR | `10.0.0.0/16` |
| Public Subnet A | `10.0.1.0/24` |
| Public Subnet B | `10.0.2.0/24` |
| Private Subnet A | `10.0.11.0/24` |
| Private Subnet B | `10.0.12.0/24` |
| Application Instances | 2 × EC2 |
| Instance Type | `t3.micro` |
| Application Server | Nginx |
| ALB Listener | HTTP/80 |
| CloudFront Viewer Protocol | HTTPS |
| WAF Logging Retention | 14 days |

---

## 6. Known Limitations and Future Improvements

The project demonstrates working security controls while retaining several opportunities for further hardening.

1. **End-to-end TLS:** CloudFront-to-ALB communication currently uses HTTP. Future improvement: configure a custom domain, provision an ACM certificate in `ap-southeast-1` for the ALB, and enforce HTTPS between CloudFront and the origin.

2. **IP Blocking Validation:** The configured IP set contains `203.0.113.10/32`, a reserved documentation-only TEST-NET address. It demonstrates IP-set configuration but does not represent a live public client IP blocking test.

3. **Rate-Limit Validation:** The per-IP rate-based rule is configured with a limit of 100 requests over a 300-second evaluation window. A high-volume live test was intentionally avoided to prevent blocking the administrator's own public IP.

4. **Alarm Granularity:** The three CloudWatch alarms currently monitor the same generic blocked-request metric. Future improvement: implement rule-specific monitoring where supported, using appropriate WAF labels, metrics, or log-based metric filters.

5. **Alert Notifications:** CloudWatch alarms do not currently have SNS notification actions. Future improvement: integrate Amazon SNS for email or other alert notifications.

6. **Custom Domain:** The project currently uses the default CloudFront distribution domain and certificate. Future improvement: configure a custom domain and appropriate ACM certificates.

These limitations are documented to distinguish implemented controls from future enhancements.

---

## 7. Repository Structure

```text
AWS-Secure-Web-Application/
│
├── README.md
│
├── docs/
│   ├── architecture.md
│   ├── security-controls.md
│   └── validation-and-evidence.md
│
├── evidence/
│   ├── cli/
│   │   ├── README.md
│   │   ├── alb-listener-rules-sanitized.txt
│   │   ├── cloudfront-status.txt
│   │   ├── cloudwatch-alarms-sanitized.json
│   │   ├── private-ec2-instances.txt
│   │   ├── subnets.txt
│   │   ├── target-health.txt
│   │   ├── vpc.txt
│   │   ├── waf-log-retention.json
│   │   ├── waf-logging-sanitized.json
│   │   └── waf-rules-sanitized.json
│   │
│   └── screenshots/
│       ├── README.md
│       ├── 01-aws-architecture.png
│       ├── 02-cloudfront-distribution.png
│       ├── 03-waf-security-rules.png
│       ├── 04-alb-listener-rules.png
│       ├── 05-private-ec2-instances.png
│       ├── 06-target-group-health.png
│       ├── 07-sqli-block-evidence.png
│       ├── 08-xss-block-evidence.png
│       ├── 09-cloudwatch-security-alarms.png
│       └── 10-waf-logging-configuration.png
│
└── scripts/
    └── collect-evidence.ps1
```

---

## 8. Project Documentation and Evidence

Additional project documentation:

- [Architecture and Network Design](docs/architecture.md)
- [Security Controls](docs/security-controls.md)
- [Validation and Evidence](docs/validation-and-evidence.md)
- [CLI Evidence](evidence/cli/)
- [Screenshot Evidence](evidence/screenshots/)

The repository includes sanitized AWS CLI outputs and screenshots documenting the architecture, infrastructure configuration, security controls, attack protection tests, and monitoring setup.

---

## 9. Security and Repository Hygiene

This is a public portfolio repository. Sensitive information must never be committed.

The repository excludes:

- AWS access keys and secret access keys.
- AWS session tokens and passwords.
- Private keys and certificates.
- CloudFront origin verification header values.
- Sensitive account-specific identifiers.
- Unredacted personal IP addresses and sensitive request or log data.

All evidence should be reviewed and sanitized before publication.

---

## 10. Project Outcome

This project demonstrates practical implementation of a layered AWS cloud security architecture, combining network segmentation, edge-based web application protection, restricted origin access, private compute infrastructure, and centralized security monitoring.

It provides hands-on experience with AWS security services and demonstrates the ability to design, deploy, validate, document, and troubleshoot a secure cloud-hosted web application.
