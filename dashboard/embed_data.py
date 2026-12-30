"""Copy the CSV files of dashboard/data into the Power BI project, so that it opens on any computer with no paths to change.

Run it after exporting new data: python dashboard/embed_data.py
"""
import re
from pathlib import Path

HERE = Path(__file__).parent
TABLES = HERE / "online-shop-funnel.SemanticModel" / "definition" / "tables"
SOURCES = {
    "Funnel": "funnel_steps",
    "Products": "products",
    "Scenarios": "scenarios",
    "Fix value": "fix_value",
    "Test size": "test_size",
}
INDENT = "\t" * 5
BLOCK = re.compile(r"Lines = \{.*?\n\t{5}\},", re.DOTALL)


def as_m_text(line: str) -> str:
    """One CSV line as a Power Query text value."""
    return '"' + line.replace("#(", "#(#)(").replace('"', '""') + '"'


def main() -> None:
    for table, csv_name in SOURCES.items():
        lines = (HERE / "data" / f"{csv_name}.csv").read_text(encoding="utf-8").splitlines()
        if len(lines) < 2:
            raise SystemExit(f"{csv_name}.csv has no data rows")
        body = ",\n".join(f"{INDENT}\t{as_m_text(line)}" for line in lines)
        block = f"Lines = {{\n{body}\n{INDENT}}},"
        path = TABLES / f"{table}.tmdl"
        text, found = BLOCK.subn(lambda _: block, path.read_text(encoding="utf-8"))
        if found != 1:
            raise SystemExit(f"{path.name}: expected one data block, found {found}")
        path.write_text(text, encoding="utf-8", newline="\n")
        print(f"{table}: {len(lines) - 1} rows")


if __name__ == "__main__":
    main()
