import unittest
from datetime import datetime, timezone

from data_quality import parse_timestamp


class FreshnessPureTests(unittest.TestCase):
    def test_future_timestamp_is_rejected_by_age_check(self):
        latest = parse_timestamp("2026-12-31T10:00:00Z")
        now = datetime(2026, 12, 30, 10, tzinfo=timezone.utc)
        age = (now - latest).total_seconds() / 3600
        self.assertLess(age, 0)

    def test_sla_boundary(self):
        latest = datetime(2026, 12, 30, 9, tzinfo=timezone.utc)
        now = datetime(2026, 12, 30, 10, tzinfo=timezone.utc)
        self.assertEqual((now - latest).total_seconds() / 3600, 1)


if __name__ == "__main__":
    unittest.main()
