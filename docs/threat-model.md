# Threat model

**Asset:** application data in Blob Storage and secrets in Key Vault.

| Threat | Control | How it is tested | What remains |
|---|---|---|---|
| Leaked storage key or connection string | Shared key access is disabled | Request with a key is refused | None for this path |
| Stolen password | The workload has no password | Code and settings review | People still need MFA and Conditional Access |
| Data read from the internet | Public access disabled, private endpoint only | Request from outside is refused | A host inside the VNet can still reach the endpoint |
| Compromised workload reads other data | Role scoped to one container | `restricted` container is denied | It can read all of `app-data` |
| Compromised workload changes data | Read-only roles | Blob and secret writes are denied | None for this path |
| DNS points to the public endpoint | Private DNS zones linked to the VNet | Names resolve to private addresses | Custom DNS servers need forwarding rules |
| Access goes unnoticed | Read, write and audit logs sent to Sentinel | Query shows allowed and denied requests | Log delivery can lag by several minutes |

## Highest remaining risk

Code running on the workload can ask the instance metadata service for a token and act as the workload. Private networking does not stop that. Useful next steps are a separate identity for each application, short data retention, and an alert on unusual read volume.
