![Zero Trust, IAM and Data Security](assets/banner.png)

# Zero Trust, IAM and Data Security

![Status](https://img.shields.io/badge/status-completed-2ea44f)
[![Checks](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-02-zero-trust-iam/actions/workflows/checks.yml/badge.svg)](https://github.com/Haris-Ali-CybersecurityAnalyst/lab-02-zero-trust-iam/actions/workflows/checks.yml)

An Azure workload that reads Blob Storage and Key Vault with a managed identity. It holds no password or key, and the data services have no public endpoint.

> [!NOTE]
> **How to read this repository.** The results are the ones recorded in the original lab. The code is a clean reference version of the design, prepared for publication with example names and addresses. It is not an export of the original environment. Lab evidence is listed in [`evidence/`](evidence/) and is added only after it has been sanitised.

## The problem

A leaked connection string is enough to read a storage account from anywhere. Removing it takes two changes that work together: identity decides *who* may read, and private networking decides *from where*. Either one alone leaves a gap.

## Architecture

![Zero Trust architecture](assets/architecture.png)

## Recorded results

![Recorded results: 8 of 8 access tests passed](assets/results.png)

- **8/8 access tests passed**, and audit telemetry was correlated with Microsoft Sentinel.
- Workloads authenticate with managed identity. No secret is stored with the application.
- Blob Storage and Key Vault are reached through Private Link and private DNS.

## Design decisions

| Decision | Reason |
|---|---|
| Role assigned on one container, not on the account | A compromised workload cannot read its neighbours |
| `allowSharedKeyAccess: false` | Account keys skip RBAC, so leaving them on would undo the design |
| Key Vault uses Azure RBAC | One permission model for both services, visible in one place |
| Public access disabled as well as a private endpoint added | A private endpoint alone does not close the public one |
| A container with no role assignment | It exists only so that a test can prove denial |

## Testing denial properly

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
| [`infra/main.bicep`](infra/main.bicep) | Identity, storage, vault, private endpoints, DNS, roles and diagnostics |
| [`tests/access_test.sh`](tests/access_test.sh) | Allowed and denied access tests |
| [`queries/access-audit.kql`](queries/access-audit.kql) | Allowed and denied requests to both services |
| [`docs/threat-model.md`](docs/threat-model.md) | Threats, controls and what remains |
| [`evidence/`](evidence/) | Evidence register |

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
