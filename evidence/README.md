# Evidence

Recorded on 25 November 2026.

| Result | File |
|---|---|
| 4/4 storage tests, before the lockdown | [`01-storage-tests-before-lockdown.txt`](logs/01-storage-tests-before-lockdown.txt), [`01-storage-tests.png`](screenshots/01-storage-tests.png) |
| 4/4 storage tests, after the lockdown | [`02-storage-tests-after-lockdown.txt`](logs/02-storage-tests-after-lockdown.txt), [`03-storage-tests-final.txt`](logs/03-storage-tests-final.txt) |
| 4/4 Key Vault tests | [`04-key-vault-tests.txt`](logs/04-key-vault-tests.txt), [`05-key-vault-tests-repeat.txt`](logs/05-key-vault-tests-repeat.txt), [`05-key-vault-tests.png`](screenshots/05-key-vault-tests.png) |
| External download blocked | [`02-external-download-blocked.png`](screenshots/02-external-download-blocked.png) |
| Storage settings | [`storage-settings.json`](data/storage-settings.json) |
| Two narrow roles | [`workload-roles.csv`](data/workload-roles.csv) |
| Requests logged by Azure | [`storage-requests.csv`](data/storage-requests.csv), [`03-denied-requests-in-sentinel.png`](screenshots/03-denied-requests-in-sentinel.png) |
| 14 repeated incidents | [`incidents.csv`](data/incidents.csv), [`alerts.csv`](data/alerts.csv), [`04-incident-5.png`](screenshots/04-incident-5.png) |
| 56 automation updates | [`automation-updates.csv`](data/automation-updates.csv) |

## What was changed before publication

- Personal names, email addresses, subscription, tenant, object and resource IDs were replaced. The same original value always gets the same placeholder within a repository, so records can still be matched.
- Public addresses became `203.0.113.x`, and the lab's home network became `192.0.2.x`. Both ranges are reserved for documentation.
- In screenshots, private details are covered with solid boxes.
- Results, times, status codes and counts were not changed.
- Azure resource names and the `10.10.x.x` addresses of the lab network are kept. They are not secrets, and they make the records readable.

Match `client_request_id` in `storage-requests.csv` with the request IDs in the test logs. The same request then appears as seen by the client and as logged by Azure.
