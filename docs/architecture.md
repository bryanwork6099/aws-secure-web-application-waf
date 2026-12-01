# Architecture and Network Design

## Architecture Diagram

```mermaid
flowchart TB
    U["Internet Users"]
    CF["Amazon CloudFront<br/>HTTPS Viewer Endpoint"]
    WAF["AWS WAF<br/>Web ACL attached to CloudFront"]

    U --> CF
    WAF -. "Inspects requests at CloudFront edge" .-> CF

    CF -->|"HTTP origin connection<br/>Custom verification header"| ALB

    subgraph VPC["AWS VPC - 10.0.0.0/16"]
        subgraph PUBLIC["Public Subnets - ap-southeast-1a and 1b"]
            ALB["Internet-facing Application Load Balancer<br/>HTTP :80<br/>Default response: 403"]
        end

        subgraph PRIVATE["Private Subnets"]
            TG["Application Target Group"]
            EC2A["EC2 Instance A<br/>Nginx<br/>10.0.11.0/24"]
            EC2B["EC2 Instance B<br/>Nginx<br/>10.0.12.0/24"]
        end

        ALB -->|"Verified requests"| TG
        TG --> EC2A
        TG --> EC2B
    end

    subgraph MON["Security Monitoring"]
        LOG["Amazon CloudWatch Logs<br/>WAF request logs"]
        CW["Amazon CloudWatch Alarms<br/>Blocked request metrics"]
    end

    WAF -.-> LOG
    WAF -.-> CW
```

## Request flow

1. A client connects to the CloudFront distribution over HTTPS.
2. AWS WAF evaluates the request at the CloudFront edge.
3. CloudFront forwards allowed traffic to the internet-facing Application Load Balancer.
4. The ALB security group permits TCP/80 only from the AWS-managed CloudFront origin-facing prefix list.
5. The ALB listener evaluates the custom origin verification header. The matching rule forwards to the application target group.
6. Requests that do not match the verification rule reach the listener's default fixed response: HTTP 403.
7. The target group routes traffic to healthy EC2 instances in private subnets.

## Network layout

| Component | CIDR / placement | Purpose |
|---|---|---|
| VPC | `10.0.0.0/16` | Isolated project network |
| Public subnet A | `10.0.1.0/24`, AZ `ap-southeast-1a` | ALB |
| Public subnet B | `10.0.2.0/24`, AZ `ap-southeast-1b` | ALB |
| Private subnet A | `10.0.11.0/24`, AZ `ap-southeast-1a` | Application EC2 |
| Private subnet B | `10.0.12.0/24`, AZ `ap-southeast-1b` | Application EC2 |

The public route table has a default route to the Internet Gateway. The private subnets use local VPC routing only; no NAT Gateway was deployed.

## Security group intent

### ALB security group
- Inbound TCP/80: CloudFront origin-facing managed prefix list only.
- No public `0.0.0.0/0` inbound rule.
- No direct administrator public-IP exception in the final configuration.

### EC2 security group
- Inbound TCP/80: source is the ALB security group.
- No inbound SSH rule.
- EC2 instances have no public IPv4 addresses.

## Load balancer listener

- Listener protocol/port: HTTP/80.
- Priority rule: matches the configured origin verification header and forwards to the application target group.
- Default action: fixed response HTTP 403 Forbidden.

The custom header value is a secret. It is intentionally omitted from this repository and all evidence.

## Transport encryption

The public viewer connection uses HTTPS to CloudFront. The current CloudFront origin protocol policy is HTTP-only because the ALB has an HTTP listener and no custom domain/certificate was configured for it. This means the CloudFront-to-ALB hop is not encrypted. This is a documented limitation, not end-to-end TLS.
