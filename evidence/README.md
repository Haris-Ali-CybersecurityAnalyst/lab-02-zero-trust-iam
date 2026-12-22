# Evidence

Each row links a recorded result to the file that proves it. **Pending** means that the result was recorded in the lab, but the file has not been sanitised and added here yet.

| Result | File to add | Status |
|---|---|---|
| 8/8 access tests | `01-access-tests.txt` | Pending |
| Private DNS resolution | `02-private-dns.txt` | Pending |
| Role assignments are narrow | `03-role-assignments.png` | Pending |
| Public access is disabled | `04-network-settings.png` | Pending |
| Audit correlation in Sentinel | `05-access-audit.csv` | Pending |

## Before a file is added

1. Remove subscription, tenant, object and workspace IDs, public IP addresses, email addresses, user names, tokens and keys. Cover them with a solid box. Blur can be reversed.
2. Check the browser address bar, the tabs and the account menu in every screenshot.
3. Remove image metadata: `exiftool -all= image.png`.
4. Give the date and the tool version in the file or beside it.
