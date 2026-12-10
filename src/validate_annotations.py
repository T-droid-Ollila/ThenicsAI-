"""Validate human-entered temporal exercise labels (no label inference)."""
import argparse
import csv
from collections import defaultdict
from pathlib import Path

FIELDS = ["video_id", "subject_id", "session_id", "start_ms", "end_ms", "exercise", "phase", "rep_id", "visibility", "reviewer", "reviewed"]
EXERCISES = {"push_up", "squat", "other", "unknown"}
PHASES = {"extended", "descending", "bottom", "ascending", "unknown"}
VISIBILITY = {"clear", "partial", "unreliable"}


def validate(path: Path) -> list[str]:
    problems = []
    intervals = defaultdict(list)
    with path.open(newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        if not reader.fieldnames or not set(FIELDS).issubset(set(reader.fieldnames)):
            return [f"Missing columns: {set(FIELDS) - set(reader.fieldnames or [])}"]
        for line_num, row in enumerate(reader, 2):
            if row["exercise"] not in EXERCISES or row["phase"] not in PHASES or row["visibility"] not in VISIBILITY:
                problems.append(f"line {line_num}: invalid exercise, phase or visibility")
            if not row["video_id"].strip() or not row["subject_id"].strip() or not row["session_id"].strip():
                problems.append(f"line {line_num}: missing identifiers")
            if row["reviewed"].lower() not in {"true", "false"}:
                problems.append(f"line {line_num}: reviewed must be true/false")
            if row["reviewed"].lower() == "true" and not row["reviewer"].strip():
                problems.append(f"line {line_num}: reviewed label requires reviewer")
            try:
                start, end = int(row["start_ms"]), int(row["end_ms"])
                if start < 0 or end <= start:
                    problems.append(f"line {line_num}: invalid time interval")
                else:
                    intervals[(row["video_id"], row["session_id"])].append((start, end, line_num))
            except ValueError:
                problems.append(f"line {line_num}: time values must be integers")
            if row["rep_id"]:
                try:
                    if int(row["rep_id"]) <= 0:
                        raise ValueError()
                except ValueError:
                    problems.append(f"line {line_num}: rep_id must be positive integer or blank")
    for key, items in intervals.items():
        items.sort()
        for previous, current in zip(items, items[1:]):
            if current[0] < previous[1]:
                problems.append(f"lines {previous[2]} and {current[2]}: overlapping segments for {key}")
    return problems


def main():
    p = argparse.ArgumentParser()
    p.add_argument("csv_path", type=Path)
    args = p.parse_args()
    issues = validate(args.csv_path)
    if issues:
        print("INVALID ANNOTATIONS")
        for item in issues:
            print("-", item)
        raise SystemExit(1)
    print("VALID: no schema, interval or overlap problems detected")


if __name__ == "__main__":
    main()
