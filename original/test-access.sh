#!/bin/bash
set -e

python3 - <<'PYTHON'
import json
import urllib.request
import urllib.error
import uuid
from datetime import datetime, timezone
from email.utils import formatdate

ACCOUNT = "sec1795502051"
BASE = f"https://{ACCOUNT}.blob.core.windows.net"

print("=" * 55)
print("ENTERPRISE ZERO TRUST SECURITY ASSESSMENT")
print(datetime.now(timezone.utc).isoformat())
print("=" * 55)

# Authenticate using Azure VM managed identity
token_url = (
    "http://169.254.169.254/metadata/identity/oauth2/token"
    "?api-version=2018-02-01"
    "&resource=https%3A%2F%2Fstorage.azure.com%2F"
)

request = urllib.request.Request(
    token_url,
    headers={"Metadata": "true"}
)

opener = urllib.request.build_opener(
    urllib.request.ProxyHandler({})
)

with opener.open(request, timeout=15) as response:
    token = json.load(response)["access_token"]

print("Managed Identity Authentication: SUCCESS")
print("Password required: NO")
print("Storage account key required: NO")

results = []

def test(name, method, path, expected, data=None,
         authenticated=True):

    request_id = "LAB2-" + str(uuid.uuid4())

    headers = {
        "x-ms-version": "2021-12-02",
        "x-ms-date": formatdate(usegmt=True),
        "x-ms-client-request-id": request_id
    }

    if authenticated:
        headers["Authorization"] = f"Bearer {token}"

    if method == "PUT":
        headers["x-ms-blob-type"] = "BlockBlob"

    req = urllib.request.Request(
        BASE + path,
        headers=headers,
        method=method,
        data=data
    )

    error = ""

    try:
        with opener.open(req, timeout=20) as response:
            status = response.status

    except urllib.error.HTTPError as exc:
        status = exc.code
        error = exc.headers.get("x-ms-error-code", "")

    except urllib.error.URLError:
        status = 0
        error = "ConnectionFailure"

    passed = status in expected
    results.append(passed)

    print("\n" + name)
    print("HTTP Status:", status)
    print("Azure Error:", error or "None")
    print("Request ID:", request_id)
    print("Result:", "PASS" if passed else "FAIL")

test(
    "TEST 1: Read authorized AI document",
    "GET",
    "/ai-documents/document.txt",
    [200]
)

test(
    "TEST 2: Unauthorized document creation",
    "PUT",
    "/ai-documents/write-test.txt",
    [403],
    b"Controlled security validation"
)

test(
    "TEST 3: Read restricted finance document",
    "GET",
    "/finance/finance.txt",
    [403]
)

test(
    "TEST 4: Anonymous document access",
    "GET",
    "/ai-documents/document.txt",
    [401, 403, 404, 409],
    authenticated=False
)

print("\n" + "=" * 55)
print(f"TOTAL TESTS: {len(results)}")
print(f"PASSED: {sum(results)}")
print(f"FAILED: {len(results) - sum(results)}")
print("=" * 55)

PYTHON
