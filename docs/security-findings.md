# Security findings and remediation log

> Training record. Update with the real Checkov output, PR URL, date, and evidence after each experiment. Do not pretend unrun tests were successful.

| Finding | Check ID | Risk | Remediation | Result / proof |
|---|---|---|---|---|
| SSH allowed from internet | CKV_AZURE_10 | Password spraying, brute-force attempts and larger attack surface if VM becomes reachable | Restrict NSG rule `source_address_prefix` to `10.60.0.0/16`; keep VM private | To be tested: PR #__, failed check URL __ |
| Public storage endpoint enabled | CKV_AZURE_59 | Broader public network exposure; access still depends on authorization | Set `public_network_access_enabled = false` | To be tested: PR #__, failed check URL __ |
| Weak storage firewall default | CKV_AZURE_35 | Broader network access if public endpoint is enabled | Set `network_rules.default_action = "Deny"` | To be tested: PR #__, failed check URL __ |
| Password authentication permitted | CKV_AZURE_149 | Password guessing and credential theft become viable | Set `disable_password_authentication = true` and use SSH public keys | To be tested: PR #__, failed check URL __ |
| VM host encryption disabled | CKV2_CUSTOM_1 | Increased disk data exposure risk | Set `encryption_at_host_enabled = true` | To be tested: PR #__, failed check URL __ |
| VM boot diagnostics omitted | CKV2_CUSTOM_2 | Reduced visibility into VM boot failures | Restore `boot_diagnostics {}` | To be tested: PR #__, failed check URL __ |

## Evidence template

- Date: __
- Branch / PR: __
- Resource and file: __
- Check ID and description: __
- Original unsafe change: __
- Business/security impact: __
- Screenshot of failed GitHub status check: __
- Remediation commit: __
- Checkov rerun / passed status URL: __
- Residual risks and why: __

**Note:** Checks have no automatically assigned high-severity status without a Prisma/Bridgecrew API-key integration. This repository treats the nine explicitly enumerated checks (including two HIGH-severity custom YAML policies) as mandatory by local policy, and reports other Checkov findings separately.
