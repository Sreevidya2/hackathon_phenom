"""Compatibility entry point for the central data-quality framework."""

import json

from data_quality import run_data_quality


def main() -> int:
    report = run_data_quality()
    print("\nConsolidated report JSON:")
    print(json.dumps(report, indent=2, default=str))
    return 0 if report["execution_status"] == "SUCCESS" and report["overall_quality_status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
