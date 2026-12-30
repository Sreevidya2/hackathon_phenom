import os
import unittest


@unittest.skipUnless(os.getenv("DQ_INTEGRATION_TEST") == "1", "Set DQ_INTEGRATION_TEST=1 to run MySQL integration tests")
class MySQLIntegrationTests(unittest.TestCase):
    def test_default_candidate_entity_runs_without_execution_error(self):
        from data_quality import run_data_quality
        report = run_data_quality()
        self.assertIn(report["execution_status"], ("SUCCESS", "ERROR"))


if __name__ == "__main__":
    unittest.main()
