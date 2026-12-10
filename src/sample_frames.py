"""Export sparse review images from local videos. NOT a substitute for temporal labeling.
Usage: python scripts/sample_frames.py --input data/training_raw --output data/review
"""
from pathlib import Path
import argparse
import csv
import hashlib

EXTENSIONS = {".mp4", ".mov", ".avi", ".mkv", ".webm"}


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--input", type=Path, required=True)
    p.add_argument("--output", type=Path, default=Path("data/review"))
    p.add_argument("--sample-fps", type=float, default=2)
    p.add_argument("--max-frames-per-video", type=int, default=150)
    args = p.parse_args()
    if args.sample_fps <= 0 or args.max_frames_per_video <= 0:
        p.error("Sample FPS and max frames must be positive")
    import cv2
    videos = sorted([x for x in args.input.rglob("*") if x.suffix.lower() in EXTENSIONS]) if args.input.is_dir() else [args.input]
    args.output.mkdir(parents=True, exist_ok=True)
    manifest = []
    for video in videos:
        cap = cv2.VideoCapture(str(video))
        if not cap.isOpened():
            print(f"SKIP: cannot open {video}")
            continue
        try:
            fps = cap.get(cv2.CAP_PROP_FPS)
            total_frames = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
            if fps <= 0 or total_frames <= 0:
                print(f"SKIP: invalid metadata {video}")
                continue
            every = max(1, int(round(fps / args.sample_fps)))
            indices = list(range(0, total_frames, every))
            if len(indices) > args.max_frames_per_video:
                # Stratify across full recording, not just the beginning.
                count = args.max_frames_per_video
                indices = sorted({indices[round(i * (len(indices) - 1) / max(count - 1, 1))] for i in range(count)})
            tag = video.stem.replace(" ", "_")[:40] + "_" + hashlib.sha1(str(video.resolve()).encode()).hexdigest()[:8]
            target = args.output / tag
            target.mkdir(parents=True, exist_ok=True)
            for idx in indices:
                cap.set(cv2.CAP_PROP_POS_FRAMES, idx)
                ok, frame = cap.read()
                if not ok:
                    continue
                filename = f"frame_{idx:07d}.jpg"
                image_path = target / filename
                if not cv2.imwrite(str(image_path), frame):
                    continue
                manifest.append({"video_path": str(video), "frame_path": str(image_path),
                                 "frame_index": idx, "approx_timestamp_ms": round(idx * 1000.0 / fps),
                                 "exercise_label": "", "phase_label": "", "notes": ""})
            print(f"Sampled {video.name}: {len(indices)} target frames")
        finally:
            cap.release()
    columns = ["video_path", "frame_path", "frame_index", "approx_timestamp_ms", "exercise_label", "phase_label", "notes"]
    with (args.output / "frames_to_review.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=columns)
        writer.writeheader()
        writer.writerows(manifest)
    print(f"Created review manifest with {len(manifest)} images")


if __name__ == "__main__":
    main()
