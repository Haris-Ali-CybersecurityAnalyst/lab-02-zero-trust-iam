#!/bin/bash
set -e

python3 - <<'PYTHON'
import json
import urllib.request
import urllib.error

VAULT = "kv-security-1795502051"
BASE = f"https://{VAULT}.vault.azure.net"

opener = urllib.request.build_opener(
    urllib.request.ProxyHandler({})
)

url = (
    "http://169.254.169.254/metadata/identity/oauth2/token"
    "?api-version=2018-02-01"
    "&resource=https%3A%2F%2Fvault.azure.net"
)

req = urllib.request.Request(
    url,
    headers={"Metadata": "true"}
)

with opener.open(req, timeout=15) as response:
    token = json.load(response)["access_token"]

print("KEY VAULT SECURITY ASSESSMENT")
print("Managed identity authentication: SUCCESS")

results = []

def test(name, path, expected, authenticated=True):
    headers = {}

    if authenticated:
        headers["Authorization"] = f"Bearer {token}"

    req = urllib.request.Request(
        BASE + path + "?api-version=7.4",
        headers=headers
    )

    try:
        with opener.open(req, timeout=20) as response:
            status = response.status

    except urllib.error.HTTPError as error:
        status = error.code

    passed = status == expected
    results.append(passed)

    print("\n" + name)
    print("HTTP Status:", status)
    print("Expected:", expected)
    print("Result:", "PASS" if passed else "FAIL")

test(
    "TEST 1: Authorized AI secret retrieval",
    "/secrets/ai-service-secret",
    200
)

test(
    "TEST 2: Restricted finance secret retrieval",
    "/secrets/finance-service-secret",
    403
)

test(
    "TEST 3: Unauthorized secret enumeration",
    "/secrets",
    403
)

test(
    "TEST 4: Anonymous secret access",
    "/secrets/ai-service-secret",
    401,
    False
)

print("\nTOTAL TESTS:", len(results))
print("PASSED:", sum(results))
print("FAILED:", len(results) - sum(results))
PYTHON
