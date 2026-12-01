# CLI evidence

Save sanitized PowerShell/AWS CLI outputs here. Prefer concise command output over full JSON dumps.

Never save:
- `aws configure` output or credential files
- origin header values or JSON files containing the secret
- unredacted WAF logs with personal IP addresses
- access tokens, session credentials, or private keys
