import unittest

from data_quality import generate_report


class ReportTests(unittest.TestCase):
    def test_overall_status_fails_for_enabled_failure(self):
        checks = {
            "Accuracy": {"passed": False, "total_records_checked": 10, "failed_records": 2},
            "Uniqueness": {"passed": True, "total_records_checked": 10, "failed_records": 0},
            "Source Freshness": {"passed": True, "total_records_checked": 10, "failed_records": 0},
        }
        report = generate_report("run-1", "source.candidates", "target.candidates", checks, "SUCCESS")
        self.assertEqual(report["overall_quality_status"], "FAIL")
        self.assertEqual(report["execution_status"], "SUCCESS")

    def test_disabled_checks_do_not_fail_overall_status(self):
        checks = {
            "Accuracy": {"passed": True, "disabled": True, "total_records_checked": 0, "failed_records": 0},
            "Uniqueness": {"passed": True, "disabled": True, "total_records_checked": 0, "failed_records": 0},
            "Source Freshness": {"passed": True, "disabled": True, "total_records_checked": 0, "failed_records": 0},
        }
        report = generate_report("run-2", "source.candidates", "target.candidates", checks, "SUCCESS")
        self.assertEqual(report["overall_quality_status"], "PASS")


if __name__ == "__main__":
    unittest.main()
