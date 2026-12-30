"""Environment-backed database and data-quality configuration."""

from dataclasses import dataclass
import os

from dotenv import load_dotenv

load_dotenv()


def _csv(name: str, default: str = "") -> list[str]:
    value = os.getenv(name, default)
    return [item.strip() for item in value.split(",") if item.strip()] if value else []


def _bool(name: str, default: bool) -> bool:
    value = os.getenv(name)
    if value is None:
        return default
    return value.strip().lower() in {"1", "true", "yes", "y", "on"}


@dataclass(frozen=True)
class DatabaseSettings:
    host: str
    port: int
    database: str
    user: str
    password: str


@dataclass(frozen=True)
class ValidationConfig:
    source: DatabaseSettings
    destination: DatabaseSettings
    source_table: str
    destination_table: str
    business_keys: list[str]
    comparison_columns: list[str]
    freshness_column: str
    freshness_sla_hours: float
    accuracy_enabled: bool = True
    uniqueness_enabled: bool = True
    freshness_enabled: bool = True


def load_config() -> ValidationConfig:
    source = DatabaseSettings(
        host=os.getenv("DQ_SOURCE_HOST", os.getenv("MYSQL_HOST", os.getenv("DB_HOST", "127.0.0.1"))),
        port=int(os.getenv("DQ_SOURCE_PORT", os.getenv("MYSQL_PORT", os.getenv("DB_PORT", "3307")))),
        database=os.getenv("DQ_SOURCE_DATABASE", os.getenv("SOURCE_DB", os.getenv("MYSQL_DATABASE", ""))),
        user=os.getenv("DQ_SOURCE_USER", os.getenv("MYSQL_USER", os.getenv("DB_USER", ""))),
        password=os.getenv("DQ_SOURCE_PASSWORD", os.getenv("MYSQL_PASSWORD", os.getenv("DB_PASSWORD", ""))),
    )
    destination = DatabaseSettings(
        host=os.getenv("DQ_DEST_HOST", os.getenv("DQ_DESTINATION_HOST", os.getenv("DB_HOST", "127.0.0.1"))),
        port=int(os.getenv("DQ_DEST_PORT", os.getenv("DQ_DESTINATION_PORT", os.getenv("DB_PORT", "3307")))),
        database=os.getenv("DQ_DEST_DATABASE", os.getenv("DQ_DESTINATION_DATABASE", os.getenv("TARGET_DB", ""))),
        user=os.getenv("DQ_DEST_USER", os.getenv("DQ_DESTINATION_USER", os.getenv("DB_USER", ""))),
        password=os.getenv("DQ_DEST_PASSWORD", os.getenv("DQ_DESTINATION_PASSWORD", os.getenv("DB_PASSWORD", ""))),
    )

    keys = _csv("DQ_BUSINESS_KEYS", "candidate_id")
    columns = _csv("DQ_COMPARISON_COLUMNS", "first_name,last_name,email,profile_status")
    if not keys:
        raise ValueError("DQ_BUSINESS_KEYS must contain at least one column")

    return ValidationConfig(
        source=source,
        destination=destination,
        source_table=os.getenv("DQ_SOURCE_TABLE", "hr_source_db.candidates"),
        destination_table=os.getenv("DQ_DESTINATION_TABLE", "hr_target_db.candidates"),
        business_keys=keys,
        comparison_columns=columns,
        freshness_column=os.getenv("DQ_FRESHNESS_COLUMN", "updated_at"),
        freshness_sla_hours=float(os.getenv("DQ_FRESHNESS_SLA_HOURS", "24")),
        accuracy_enabled=_bool("DQ_ENABLE_ACCURACY", True),
        uniqueness_enabled=_bool("DQ_ENABLE_UNIQUENESS", True),
        freshness_enabled=_bool("DQ_ENABLE_FRESHNESS", True),
    )
