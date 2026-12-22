"""Check the test logs against the requests that Azure recorded."""

import csv
import re
import unittest
from pathlib import Path

EVIDENCE = Path(__file__).parents[1] / "evidence"


def rows(name):
    with open(EVIDENCE / "data" / name, newline="", encoding="utf-8") as file:
        return list(csv.DictReader(file))


class EvidenceTest(unittest.TestCase):
    def test_every_log_reports_four_passes(self):
        logs = sorted((EVIDENCE / "logs").glob("*.txt"))
        self.assertEqual(len(logs), 5)
        for log in logs:
            text = log.read_text(encoding="utf-8")
            self.assertEqual(text.count("Result: PASS"), 4, log.name)
            self.assertNotIn("Result: FAIL", text, log.name)

    def test_azure_logged_the_same_status_for_each_request(self):
        logged = {r["client_request_id"]: r["http_status"] for r in rows("storage-requests.csv")}
        matched = 0
        for log in (EVIDENCE / "logs").glob("*storage*.txt"):
            text = log.read_text(encoding="utf-8")
            for status, request in re.findall(
                r"HTTP Status: (\d+)\n.*\nRequest ID: (\S+)", text
            ):
                self.assertEqual(logged[request], status)
                matched += 1
        self.assertEqual(matched, 12)

    def test_fourteen_incidents(self):
        self.assertEqual(len(rows("incidents.csv")), 14)
        self.assertEqual(len(rows("automation-updates.csv")), 56)


if __name__ == "__main__":
    unittest.main()
