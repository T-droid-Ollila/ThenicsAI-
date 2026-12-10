"""Offline replay of landmark stream through mobile-portable ThenicsAI logic.
Usage: python scripts/analyze_landmarks.py --input data/pose_frames.jsonl --exercise push_up
"""
import argparse
import csv
import json
from pathlib import Path
from thenics_core import MovementEngine


def main():
    p = argparse.ArgumentParser(description="Replay pose frames through the movement engine")
    p.add_argument("--input", type=Path, required=True, help="JSONL pose records")
    p.add_argument("--exercise", choices=["push_up", "squat"], required=True)
    p.add_argument("--output", type=Path, default=Path("data/feedback.csv"))
    args = p.parse_args()
    engine = MovementEngine(args.exercise)
    rows = []
    with args.input.open(encoding="utf-8") as f:
        for line_number, line in enumerate(f, 1):
            if not line.strip():
                continue
            frame = json.loads(line)
            try:
                rows.append(engine.process(frame))
            except Exception as exc:
                raise RuntimeError(f"Error at input line {line_number}: {exc}") from exc
    args.output.parent.mkdir(parents=True, exist_ok=True)
    fieldnames = ["timestamp_ms", "exercise", "status", "message", "side", "angle_deg", "smoothed_angle_deg", "phase", "reps"]
    with args.output.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    print(f"Processed {len(rows)} landmark frames; counted {engine.counter.count} repetitions")
    print(f"Feedback saved to {args.output}")


if __name__ == "__main__":
    main()
