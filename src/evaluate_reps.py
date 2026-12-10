"""Compare one video/session's detected completion events against HUMAN-REVIEWED annotations.

A ground-truth repetition completion is the end_ms of its 'ascending' phase.
Use only reviewed=true labels. Does not automatically label data.
"""
import argparse
import csv
from pathlib import Path


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--labels", type=Path, required=True)
    p.add_argument("--feedback", type=Path, required=True)
    p.add_argument("--video-id", required=True)
    p.add_argument("--exercise", choices=["push_up", "squat"], required=True)
    p.add_argument("--tolerance-ms", type=int, default=350)
    args = p.parse_args()
    if args.tolerance_ms < 0:
        p.error("--tolerance-ms must be >= 0")
    truth = {}
    with args.labels.open(newline="", encoding="utf-8-sig") as f:
        for row in csv.DictReader(f):
            if row["video_id"] == args.video_id and row["exercise"] == args.exercise and row["phase"] == "ascending" and row["reviewed"].lower() == "true" and row["rep_id"]:
                truth[(row["session_id"], row["rep_id"])] = int(row["end_ms"])
    if not truth:
        raise SystemExit("No HUMAN-REVIEWED ascending-phase completion labels found; label the real video first")
    with args.feedback.open(newline="", encoding="utf-8") as f:
        preds = sorted(int(row["timestamp_ms"]) for row in csv.DictReader(f) if row["status"] == "REP_COMPLETED")
    matches = 0
    unmatched = list(sorted(truth.values()))
    for t in preds:
        if not unmatched:
            break
        best = min(range(len(unmatched)), key=lambda k: abs(unmatched[k] - t))
        if abs(unmatched[best] - t) <= args.tolerance_ms:
            matches += 1
            unmatched.pop(best)
    precision = matches / len(preds) if preds else 0.0
    recall = matches / len(truth)
    print(f"Ground-truth reps: {len(truth)}, predicted reps: {len(preds)}, matched: {matches}")
    print(f"Count absolute error: {abs(len(preds) - len(truth))}")
    print(f"Event precision: {precision:.3f}, event recall: {recall:.3f} (tolerance: ±{args.tolerance_ms}ms)")

if __name__ == "__main__":
    main()
