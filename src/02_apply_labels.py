"""Attach human-reviewed exercise interval labels to extracted video frames.

An unlabeled or unreviewed interval is NEVER silently treated as ground truth.
"""

# Read and write our CSV data without loading image pixels.
import csv
# Count labeling outcomes for a useful summary.
from collections import Counter, defaultdict
# Convert command-line paths into script inputs.
from pathlib import Path
# Parse flags from PowerShell commands.
import argparse

# Exercise labels agreed upon before annotation starts.
ALLOWED = {"push_up", "squat", "plank", "transition", "other"}


def load_intervals(path: Path) -> dict[str, list[dict]]:
    """Load intervals, reject invalid time ranges and overlapping labels."""
    # Map each video ID to the intervals annotated for that video.
    by_video = defaultdict(list)
    # Open human annotations as a UTF-8 CSV file.
    with path.open(newline="", encoding="utf-8-sig") as file:
        # Read each annotation as a dictionary of column names to strings.
        reader = csv.DictReader(file)
        # Check that all mandatory columns are present.
        required = {"video_id", "start_sec", "end_sec", "exercise", "reviewed"}
        if not required.issubset(reader.fieldnames or []):
            raise ValueError(f"Missing interval columns: {required}")
        # Examine every manually created interval.
        for line_no, row in enumerate(reader, start=2):
            # Ignore completely blank CSV rows.
            if not any((value or "").strip() for value in row.values()):
                continue
            # Identify the source recording; it must match frame_manifest.csv.
            video_id = row["video_id"].strip()
            # Convert annotation boundaries to numeric seconds.
            start = float(row["start_sec"])
            end = float(row["end_sec"])
            # Normalize the human-assigned exercise class.
            exercise = row["exercise"].strip().lower()
            # Interpret explicit review approval, without assuming it.
            review_text = row["reviewed"].strip().lower()
            # Validate video identity and time direction.
            if not video_id or start < 0 or end <= start:
                raise ValueError(f"Invalid interval at CSV line {line_no}")
            # Reject unrecognized labels rather than silently renaming them.
            if exercise not in ALLOWED:
                raise ValueError(f"Unknown exercise {exercise!r} at line {line_no}")
            # Require an explicit review state.
            if review_text not in {"yes", "no", "1", "0"}:
                raise ValueError(f"Use yes/no for reviewed at line {line_no}")
            # Store a normalized interval for this recording.
            by_video[video_id].append({
                "start": start,
                "end": end,
                "exercise": exercise,
                "reviewed": review_text in {"yes", "1"},
            })
    # Validate interval ordering independently for each video.
    for video_id, intervals in by_video.items():
        # Sort intervals by their starting timestamp.
        intervals.sort(key=lambda item: item["start"])
        # Compare each interval to the next one.
        for previous, current in zip(intervals, intervals[1:]):
            # Disallow ambiguous overlap; touching endpoints are allowed.
            if current["start"] < previous["end"]:
                raise ValueError(f"Overlapping intervals for {video_id}")
    # Return the verified annotation structure.
    return by_video


def apply_labels(manifest: Path, intervals_path: Path, output: Path) -> None:
    """Produce an annotated CSV without changing the original frame files."""
    # Read and validate human-labeled time intervals.
    intervals_by_video = load_intervals(intervals_path)
    # Create the output directory when it does not exist.
    output.parent.mkdir(parents=True, exist_ok=True)
    # Track how many frames receive each status.
    counts = Counter()
    # Open the original metadata and final labeled CSV.
    with (manifest.open(newline="", encoding="utf-8-sig") as src,
          output.open("w", newline="", encoding="utf-8") as dst):
        # Read metadata rows by column name.
        reader = csv.DictReader(src)
        # Preserve source columns and add our annotation fields.
        columns = list(reader.fieldnames or []) + ["exercise", "label_status"]
        # Set up the labeled output writer.
        writer = csv.DictWriter(dst, fieldnames=columns)
        # Write the labeled output header.
        writer.writeheader()
        # Visit every extracted frame's metadata row.
        for row in reader:
            # Find the source video to which this frame belongs.
            video_id = row["video_id"]
            # Retrieve the timestamp produced by video decoding.
            timestamp = float(row["timestamp_sec"])
            # Leave the label empty until we find a verified interval.
            exercise, status = "", "unlabeled"
            # Look through annotations for this source recording.
            for interval in intervals_by_video.get(video_id, []):
                # Use half-open intervals: start <= time < end.
                if interval["start"] <= timestamp < interval["end"]:
                    # Distinguish approved labels from unreviewed candidates.
                    if interval["reviewed"]:
                        exercise, status = interval["exercise"], "reviewed"
                    else:
                        status = "unreviewed"
                    # Overlaps were already rejected, so stop searching.
                    break
            # Save our newly determined exercise class.
            row["exercise"] = exercise
            # Save annotation quality/provenance independently.
            row["label_status"] = status
            # Write the combined frame+label metadata.
            writer.writerow(row)
            # Update the summary counter.
            counts[status] += 1
    # Tell the user where the labeled dataset was written.
    print(f"Labeled manifest: {output}")
    # Print the number of approved, unreviewed and unlabeled frames.
    print("Frame label counts:", dict(counts))


if __name__ == "__main__":
    # Create the command-line argument parser.
    parser = argparse.ArgumentParser(description="Apply human exercise labels")
    # Input: frame metadata from the first script.
    parser.add_argument("--manifest", default="data/frame_manifest.csv", type=Path)
    # Input: a CSV whose intervals have been reviewed by a human.
    parser.add_argument("--intervals", default="data/labels/exercise_intervals.csv", type=Path)
    # Output: original frame metadata plus labels.
    parser.add_argument("--output", default="data/labeled_frames.csv", type=Path)
    # Read the user's command-line options.
    args = parser.parse_args()
    # Join video frames with trustworthy interval labels.
    apply_labels(args.manifest, args.intervals, args.output)
