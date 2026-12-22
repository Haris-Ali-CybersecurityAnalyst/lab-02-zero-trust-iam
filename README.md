![Zero Trust, IAM and Data Security](assets/banner.png)

# Zero Trust, IAM and Data Security

![Status](https://img.shields.io/badge/status-completed-2ea44f)
[![Checks](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-02-zero-trust-iam/actions/workflows/checks.yml/badge.svg)](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-02-zero-trust-iam/actions/workflows/checks.yml)

An Azure workload that reads Blob Storage and Key Vault with a managed identity. It holds no password or key, and Blob Storage accepts no traffic from the public internet.

> [!NOTE]
> **How to read this repository.** [`original/`](original/) holds the test scripts and detection rule used in the lab. [`evidence/`](evidence/) holds what the lab recorded. Account names, IDs and addresses were removed or replaced before publication, and [`evidence/README.md`](evidence/README.md) says how. The rest of the code is a separate reference version, prepared for publication after the lab.

## The problem

A leaked connection string is enough to read a storage account from anywhere. Removing it takes two changes that work together: identity decides *who* may read, and private networking decides *from where*. Either one alone leaves a gap.

## Architecture

![Zero Trust architecture](assets/architecture.png)

## Recorded results

![Recorded results: 8 of 8 access tests passed](assets/results.png)

| Test from the lab VM | HTTP status | Meaning |
|---|---:|---|
| Read the approved document | 200 | Allowed |
| Create a document | 403 | Denied by role |
| Read the finance document | 403 | Denied by role |
| Read a document without signing in | 401 | Denied |
| Read the approved secret | 200 | Allowed |
| Read the finance secret | 403 | Denied by role |
| List all secrets | 403 | Denied by role |
| Read a secret without signing in | 401 | Denied |

The four storage tests were repeated after public network access was turned off, and all four gave the same result. An administrator outside the network, who had uploaded those files earlier, was then refused.

> **Scope.** In this lab, the private endpoint and the public lockdown covered Blob Storage. Key Vault was protected by roles only. Its public access was closed later, in [Lab 05](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-05-cloud-security-posture).

## In the lab

![Storage tests run from the VM with its managed identity](evidence/screenshots/01-storage-tests.png)

*Storage tests run from the VM with its managed identity*

![The denied requests in Microsoft Sentinel. Object IDs and the external address are covered](evidence/screenshots/03-denied-requests-in-sentinel.png)

*The denied requests in Microsoft Sentinel. Object IDs and the external address are covered*

## What the detection got wrong

A Sentinel rule raises an incident when one workload is denied twice or more. It worked, and it was noisy: **a handful of test requests produced 14 incidents**, one every five minutes for about an hour.

The cause is in the [rule](original/workload-permission-violation-rule.kql). It runs every 5 minutes, looks back a full hour, and has alert grouping turned off, so it finds the same denials on every run. Grouping alerts by workload, or reading only newly ingested rows, would fix it. The incidents are listed in [`incidents.csv`](evidence/data/incidents.csv).

## Design decisions

| Decision | Reason |
|---|---|
| Role assigned on one container, not on the account | A compromised workload cannot read its neighbours |
| `allowSharedKeyAccess: false` | Account keys skip RBAC, so leaving them on would undo the design |
| Key Vault uses Azure RBAC | One permission model for both services, visible in one place |
| Public access disabled as well as a private endpoint added | A private endpoint alone does not close the public one |
| A container with no role assignment | It exists only so that a test can prove denial |

## Testing denial properly in the reference version

A test that expects failure passes for the wrong reasons if the network is down or the command has a typo. [`tests/access_test.sh`](tests/access_test.sh) counts a denial only when Azure returns an authorization error. Any other error is a failed test.

| Reference test | Expected |
|---|---|
| Blob and Key Vault names resolve to private addresses | Yes, both |
| List blobs in `app-data` | Allowed |
| Read a secret | Allowed |
| List blobs in `restricted` | Denied |
| Write a blob | Denied |
| Write a secret | Denied |

## Repository map

| Path | Purpose |
|---|---|
| [`original/`](original/) | **Test scripts, test files, rule and automation used in the lab** |
| [`evidence/`](evidence/) | Test logs, storage requests, role assignments and five screenshots |
| [`infra/main.bicep`](infra/main.bicep) | Reference template: identity, storage, vault, private endpoints, DNS, roles and diagnostics |
| [`tests/access_test.sh`](tests/access_test.sh) | Reference test: allowed and denied access tests |
| [`queries/access-audit.kql`](queries/access-audit.kql) | Allowed and denied requests to both services |
| [`docs/threat-model.md`](docs/threat-model.md) | Threats, controls and what remains |

## Deploy and test

```bash
az group create --name ztlab-rg --location westeurope
az deployment group create --resource-group ztlab-rg --template-file infra/main.bicep \
  --parameters workspaceId=<log-analytics-resource-id>

# On a VM in the workload subnet with the managed identity attached:
STORAGE=<account> VAULT=<vault> CLIENT_ID=<client-id> ./tests/access_test.sh
```

Create a secret named `app-secret` first, with an administrator identity on the private network.

## Limits

- The reference template compiles, and the test script was exercised against a simulated Azure CLI. Neither has been run together in a live subscription.
- Purge protection cannot be turned off, so a deleted vault keeps its name until retention ends.

## Related labs

- [Lab 01: Enterprise Cloud SOC](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-01-enterprise-cloud-soc) receives the audit logs.
- [Lab 05: Cloud Security Posture](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-05-cloud-security-posture) checks these same settings across a subscription.

---

**Haris Ali** · [GitHub](https://github.com/Haris-Ali-CybersecurityAnalyst) · [LinkedIn](https://www.linkedin.com/in/harisali-infosec) · [All labs](https://github.com/Haris-Ali-CybersecurityAnalyst/cybersecurity-labs-portfolio)
