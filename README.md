# Project 6 — Azure IaC Security Scanning with Terraform, Checkov & GitHub Actions

**Automated DevSecOps security checks for Azure infrastructure before code reaches production.**

This project demonstrates **shift-left security** by integrating [Checkov](https://www.checkov.io/) into a GitHub Actions CI pipeline. Every pull request targeting `main` is checked for Terraform formatting, configuration validity, and selected infrastructure security risks. When a mandatory policy fails, a required GitHub status check can prevent the pull request from being merged.

## 🎥 Video Walkthrough

> **Watch the live Project 6 walkthrough on YouTube:**
>
> **[▶ Add the YouTube video link here](https://youtu.be/ru-uciF3pnQ)**


In the walkthrough, I recreate the project live using commands and configurations prepared in advance, explaining the architecture, the automated scans, intentionally introduced misconfigurations, and the fixes that restore the security gate.

## 🎯 Project Objectives

- Define an isolated Azure environment using Terraform.
- Validate Terraform automatically with GitHub Actions.
- Scan the infrastructure code using built-in Checkov checks and custom policies.
- Detect risky configurations, including unrestricted SSH, exposed Storage network endpoints, and missing VM security controls.
- Require passing security checks before pull requests can be merged into `main`.
- Document the security risk, the fix, and the resulting pipeline evidence for each controlled test.

## 🏗️ Architecture

```mermaid
flowchart TD
    A[Developer changes Terraform code] --> B[GitHub pull request to main]
    B --> C[GitHub Actions security workflow]
    C --> D[Terraform format and validate]
    D --> E[Checkov built-in and custom policies]
    E --> F{Mandatory checks pass?}
    F -->|No| G[Required check fails: merge blocked]
    G --> H[Fix and push remediation]
    H --> C
    F -->|Yes| I[Required check passes: merge permitted]
    I -. Optional, separate step .-> J[Terraform deployment to Azure]
    J --> K[Resource Group, VNet, NSG, Storage, Linux VM]
```

**Note:** The GitHub Actions workflow scans and validates only; it does **not** run `terraform apply` or deploy to Azure. Deployment is an optional, separate exercise.

## 🧰 Technology Stack

| Tool | Role |
| --- | --- |
| Terraform | Define Azure infrastructure as code |
| Microsoft Azure | Optional deployment target |
| Checkov | Scan Terraform for policy violations |
| GitHub Actions | Automate validation and scanning on pull requests |
| GitHub branch protection | Require a successful security gate before merging |
| YAML custom policies | Enforce additional VM security requirements |

## 📁 Repository Structure

```text
azure-iac-checkov-security/
├── .github/
│   └── workflows/
│       └── iac-security.yml
├── infra/
│   ├── versions.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── networking.tf
│   ├── storage.tf
│   ├── compute.tf
│   └── outputs.tf
├── policies/
│   ├── vm-boot-diagnostics.yaml
│   └── vm-encryption-at-host.yaml
├── docs/
│   └── security-findings.md
├── .gitignore
└── README.md
```

After running `terraform init`, commit the generated `infra/.terraform.lock.hcl` to make provider selection reproducible in CI.

## ✅ Prerequisites

- Git and Git Bash (Windows) or another supported terminal
- Terraform CLI
- Python 3 and pip
- GitHub account and repository
- Azure CLI, Azure subscription, and an SSH key **only if you choose to deploy**

The complete scanning and pull-request demonstration can be performed **without creating Azure resources**.

## 🚀 Getting Started

Run the commands from the repository root in **Git Bash**.

### 1. Install Checkov

```bash
python -m venv .venv
source .venv/Scripts/activate
python -m pip install 'checkov>=3.2,<4'
checkov --version
```

### 2. Initialize and validate Terraform

```bash
terraform -chdir=infra init -backend=false
terraform -chdir=infra fmt -recursive
terraform -chdir=infra validate
```

### 3. Run the full informational security scan

```bash
checkov -d . \
  --framework terraform \
  --external-checks-dir policies \
  --soft-fail \
  --quiet
```

This reports built-in and custom policy findings without failing the command. Findings from the full report should still be reviewed and documented.

### 4. Run the required security-policy gate

```bash
checkov -d . \
  --framework terraform \
  --external-checks-dir policies \
  --check CKV_AZURE_10,CKV_AZURE_34,CKV_AZURE_35,CKV_AZURE_44,CKV_AZURE_59,CKV_AZURE_92,CKV_AZURE_149,CKV2_CUSTOM_1,CKV2_CUSTOM_2 \
  --quiet
```

The required gate returns a failure status if a selected check fails. This lab uses a **curated list of Checkov policy IDs**, not a blanket HIGH-severity threshold. The latter may require a Checkov platform integration depending on the filtering method used.

## 🔐 Mandatory Security Policies

| Policy | Security control |
| --- | --- |
| `CKV_AZURE_10` | Prevent unrestricted SSH access |
| `CKV_AZURE_34` | Prevent public blob containers |
| `CKV_AZURE_35` | Deny unrestricted Storage network access |
| `CKV_AZURE_44` | Enforce secure TLS settings |
| `CKV_AZURE_59` | Disable public Storage network access |
| `CKV_AZURE_92` | Use managed VM disks |
| `CKV_AZURE_149` | Disable VM password authentication |
| `CKV2_CUSTOM_1` | Require VM encryption at host |
| `CKV2_CUSTOM_2` | Require VM boot diagnostics |

The final two checks are custom YAML policies stored in `policies/`.

## ⚙️ GitHub Actions Pipeline

Workflow: **`.github/workflows/iac-security.yml`**

The pipeline runs on:

- Pull requests targeting `main`
- Pushes to `main`
- Manual dispatch through GitHub Actions

Pipeline stages: **Checkout → Terraform setup → Formatting → Init → Validate → Checkov informational report → Mandatory security gate.**

No Azure secrets or cloud login are needed to run this workflow.

### Make failed checks block merging

1. Push the secure baseline to `main` and allow the first workflow run to finish.
2. In your GitHub repository, open **Settings → Branches** (or an applicable ruleset).
3. Add a protection rule for `main` and require pull requests before merging.
4. Enable **Require status checks to pass before merging**.
5. Select the required job **`terraform-checkov-gate`**.
6. Save the rule and verify that an intentionally failing pull request cannot be merged.

A failing workflow by itself does not guarantee blocked merging; the repository rule must enforce the required status check. Feature availability may depend on repository visibility and GitHub plan.

## 🧪 Controlled Security Tests

**Do not deploy intentionally insecure configurations.** Perform each experiment on a separate test branch and open a pull request to `main`.

| Test | Intentionally insecure change | Expected policy | Remediation |
| --- | --- | --- | --- |
| Open SSH | In `infra/networking.tf`, change `source_address_prefix` to `0.0.0.0/0` | `CKV_AZURE_10` | Restore `10.60.0.0/16` |
| Public Storage endpoint | In `infra/storage.tf`, set `public_network_access_enabled = true` | `CKV_AZURE_59` | Restore `false` |
| Missing boot diagnostics | Remove `boot_diagnostics {}` from `infra/compute.tf` | `CKV2_CUSTOM_2` | Restore the block |
| VM encryption disabled | Set `encryption_at_host_enabled = false` in `infra/compute.tf` | `CKV2_CUSTOM_1` | Restore `true` |

Example test workflow:

```bash
git checkout main
git pull origin main
git checkout -b test/unsafe-ssh

# Edit infra/networking.tf to introduce the test misconfiguration.
git add infra/networking.tf
git commit -m "Test: introduce unrestricted SSH access"
git push -u origin test/unsafe-ssh
```

Open a GitHub pull request, inspect the failed `terraform-checkov-gate`, remediate the file, then commit and push again. Verify the **same pull request** passes before merging or closing it.

## 📝 Security Findings and Evidence

See **[`docs/security-findings.md`](docs/security-findings.md)** for the security findings log.

For each test, capture:

1. Finding ID and affected Terraform resource
2. Misconfiguration and security risk
3. Failed GitHub Actions check / blocked merge evidence
4. Remediation made to the Terraform code
5. Successful rerun and relevant commit or pull request URL

Only describe tests as successful after reviewing the actual pipeline output.

## ☁️ Optional Azure Deployment

Deployment is **not required** for the IaC security-gate demonstration and may incur charges. Deploy only the secure configuration from `main`.

```bash
az login
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"

# Generate a project-specific SSH public/private key pair (once).
ssh-keygen -t ed25519 -f "$HOME/.ssh/iac_security_p6" -N ""

terraform -chdir=infra plan \
  -var "ssh_public_key=$(cat "$HOME/.ssh/iac_security_p6.pub")" \
  -out=tfplan

# Review the plan, then deploy:
terraform -chdir=infra apply tfplan
```

The example uses the `canadacentral` region, a private VM **without a public IP**, and a Storage account with public network access disabled. VM availability and encryption-at-host support vary by subscription and region. The Storage data plane is intentionally inaccessible without additional private connectivity configuration.

### Cleanup

```bash
terraform -chdir=infra destroy \
  -var "ssh_public_key=$(cat "$HOME/.ssh/iac_security_p6.pub")"

# Confirm the project's resource group is gone:
az group exists --name rg-iac-security-project6
```

If you only performed scanning and PR tests, no Azure resources were created and there is no cloud cleanup required.

## 🛠️ Troubleshooting

| Issue | What to check |
| --- | --- |
| `checkov: command not found` | Activate `.venv`, then reinstall Checkov if necessary |
| Terraform format job fails | Run `terraform -chdir=infra fmt -recursive` and commit changes |
| CI Terraform init fails | Commit `infra/.terraform.lock.hcl` after local `terraform init` |
| Custom policy is not detected | Confirm YAML files are present and `--external-checks-dir policies` is used |
| Required check doesn't block PR | Configure branch protection for `terraform-checkov-gate` |
| Azure VM SKU is unavailable | Use a supported regional size with encryption-at-host support |

## 💼 Skills Demonstrated

**Azure Cloud Security · Terraform · Infrastructure as Code · DevSecOps · Checkov · GitHub Actions · CI/CD Security · Policy as Code · Pull Request Governance · Security Remediation**

---

**Project takeaway:** Infrastructure security is most effective when it is built into the development workflow. This project shows how automated scanning can catch misconfigurations early, require remediation, and keep auditable evidence of security decisions before production changes are made.
