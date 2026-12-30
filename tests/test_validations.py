import unittest

from data_quality import normalize_value, parse_timestamp


class PureValidationTests(unittest.TestCase):
    def test_normalization(self):
        self.assertEqual(normalize_value("100.00"), 100)
        self.assertIsNone(normalize_value(None))

    def test_timezone_naive_timestamp_is_utc(self):
        parsed = parse_timestamp("2026-12-30 10:00:00")
        self.assertEqual(str(parsed.tzinfo), "UTC")

    def test_z_timestamp_is_normalized(self):
        parsed = parse_timestamp("2026-12-30T10:00:00Z")
        self.assertEqual(parsed.hour, 10)


if __name__ == "__main__":
    unittest.main()
