#!/usr/bin/env bash
# Prove what the workload identity can do and, more importantly, what it cannot.
# Run on a VM in the workload subnet that has the user-assigned identity.
#
# Usage: STORAGE=<account> VAULT=<name> CLIENT_ID=<id> ./access_test.sh
set -uo pipefail
: "${STORAGE:?}" "${VAULT:?}" "${CLIENT_ID:?}"

pass=0 fail=0

report() { # name, ok (0 = as expected), detail
  if [[ $2 -eq 0 ]]; then
    pass=$((pass + 1)); printf 'PASS  %s\n' "$1"
  else
    fail=$((fail + 1)); printf 'FAIL  %s (%s)\n' "$1" "$3"
  fi
}

allow() { # name, command...
  local name=$1 out; shift
  if out=$("$@" 2>&1); then report "$name" 0 ''; else report "$name" 1 "${out:0:160}"; fi
}

deny() { # name, command...
  # Only an authorization error counts. A timeout or a typo is not proof of denial.
  local name=$1 out; shift
  if out=$("$@" 2>&1); then
    report "$name" 1 'access was granted'
  elif grep -qiE 'AuthorizationPermissionMismatch|AuthorizationFailure|KeyBasedAuthenticationNotPermitted|Forbidden|required permissions' <<<"$out"; then
    report "$name" 0 ''
  else
    report "$name" 1 "failed for another reason: ${out:0:160}"
  fi
}

private_dns() { # name, host
  local ip; ip=$(getent ahostsv4 "$2" | awk 'NR==1 {print $1}')
  case $ip in
    10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[01].*) report "$1" 0 '' ;;
    *) report "$1" 1 "resolved to '${ip:-nothing}'" ;;
  esac
}

az login --identity --client-id "$CLIENT_ID" --output none || exit 2
blob=(az storage blob --account-name "$STORAGE" --auth-mode login --output none)
secret=(az keyvault secret --vault-name "$VAULT" --output none)

private_dns 'Blob endpoint resolves to a private address' "$STORAGE.blob.core.windows.net"
private_dns 'Key Vault endpoint resolves to a private address' "$VAULT.vault.azure.net"
allow 'Read a blob in app-data' "${blob[@]:0:3}" list --container-name app-data "${blob[@]:3}"
allow 'Read a secret' "${secret[@]:0:3}" show --name app-secret "${secret[@]:3}"
deny  'Read a blob in restricted' "${blob[@]:0:3}" list --container-name restricted "${blob[@]:3}"
deny  'Write a blob in app-data' "${blob[@]:0:3}" upload --container-name app-data --name probe.txt --data probe "${blob[@]:3}"
deny  'Write a secret' "${secret[@]:0:3}" set --name probe --value probe "${secret[@]:3}"

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[[ $fail -eq 0 ]]
