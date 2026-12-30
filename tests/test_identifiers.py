import unittest

from data_quality import quote_table, validate_identifier


class IdentifierTests(unittest.TestCase):
    def test_valid_table(self):
        self.assertEqual(quote_table("hr_source_db.candidates"), "`hr_source_db`.`candidates`")

    def test_rejects_injection(self):
        with self.assertRaises(ValueError):
            validate_identifier("candidate_id; DROP TABLE candidates")

    def test_rejects_bad_table_shape(self):
        with self.assertRaises(ValueError):
            quote_table("db.schema.table")


if __name__ == "__main__":
    unittest.main()
