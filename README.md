# Project 6 — Terraform + Checkov + GitHub Actions IaC Security Gate

**Purpose:** Demonstrate shift-left Azure infrastructure security without provisioning Azure resources.

## Scope
Terraform models a separate Azure resource group, VNet/private subnet, NSG, Storage Account and Linux VM. GitHub Actions validates Terraform and runs Checkov on each pull request targeting `main`. The full report is informational; a curated security baseline including two custom YAML policies is enforced by a required GitHub branch-protection check.

## Quick start (Git Bash, Windows)

```bash
python -m pip install 'checkov>=3.2,<4'
terraform -chdir=infra init -backend=false
terraform -chdir=infra fmt -recursive
terraform -chdir=infra validate
checkov -d . --framework terraform --external-checks-dir policies --soft-fail --quiet
checkov -d . --framework terraform --external-checks-dir policies --check CKV_AZURE_10,CKV_AZURE_34,CKV_AZURE_35,CKV_AZURE_44,CKV_AZURE_59,CKV_AZURE_92,CKV_AZURE_149,CKV2_CUSTOM_1,CKV2_CUSTOM_2 --quiet
```

Commit `infra/.terraform.lock.hcl` along with source, but never commit `.tfstate` files, `.terraform` directories, private keys or `*.tfvars`.

## Controlled security tests

1. Protect `main` and require the unique status check `terraform-checkov-gate` after the first workflow run.
2. Branch from `main`: `git checkout -b test/unsafe-nsg`.
3. In `infra/networking.tf`, change `source_address_prefix` from `10.60.0.0/16` to `0.0.0.0/0`.
4. Commit/push, open a pull request, and confirm `CKV_AZURE_10` fails and merge is blocked.
5. Change source CIDR back; commit/push; confirm the job passes.
6. Repeat with `infra/storage.tf`: change `public_network_access_enabled` to `true` (CKV_AZURE_59) or `network_rules.default_action` to `Allow` (CKV_AZURE_35).
7. In `infra/compute.tf`, delete `boot_diagnostics {}` on a new branch. The custom `CKV2_CUSTOM_2` policy should block the PR. Restore it and rerun.
8. Change `encryption_at_host_enabled` to `false` in a separate branch. The custom `CKV2_CUSTOM_1` policy should block the PR. Restore it.
9. Document actual output and commits in `docs/security-findings.md`.

**Do not apply intentionally insecure code.**

## Optional Azure deployment (may cost money)

```bash
az login
az account show --output table
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
ssh-keygen -t ed25519 -f "$HOME/.ssh/iac_security_p6" -N ""
terraform -chdir=infra plan -var "ssh_public_key=$(cat "$HOME/.ssh/iac_security_p6.pub")" -out=tfplan
terraform -chdir=infra apply tfplan
terraform -chdir=infra destroy -var "ssh_public_key=$(cat "$HOME/.ssh/iac_security_p6.pub")"
```

A VM SKU must be available and support encryption-at-host in your region. Feature registration or additional account permissions may be needed. This design uses a private VM with no public IP; it is not accessible directly from the internet. With the public Storage endpoint disabled and no private endpoint configured, clients cannot reach the Storage data plane, by design for this security lab.

## Scope and limits

- No Azure credentials or deployment in CI.
- No severity filtering without Checkov platform integration; curated check IDs implement a local mandatory policy.
- Full-scan findings outside the mandatory baseline need documented review and risk handling.
- Branch protection must be configured in GitHub; a workflow failure alone does not block a merge.
- Public GitHub repositories support required status checks on GitHub Free; private repository protection depends on plan.
