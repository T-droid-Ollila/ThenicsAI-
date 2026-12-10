"""Development-only local video → MediaPipe 33-landmark JSONL converter.

Requires: pip install opencv-python mediapipe
Requires a separately downloaded official .task model (see README).
This tool does NOT upload the video. End users will use a live phone camera later.
For variable-frame-rate videos, replace OpenCV timestamps with PyAV PTS.
"""
from pathlib import Path
import argparse
import json


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--video", type=Path, required=True)
    p.add_argument("--model", type=Path, required=True)
    p.add_argument("--output", type=Path, required=True)
    p.add_argument("--sample-fps", type=float, default=12)
    args = p.parse_args()
    if args.sample_fps <= 0:
        p.error("--sample-fps must be > 0")
    if not args.video.is_file() or not args.model.is_file():
        p.error("Video and model file paths must exist")

    import cv2
    import mediapipe as mp

    capture = cv2.VideoCapture(str(args.video))
    if not capture.isOpened():
        raise RuntimeError("Could not open input video")
    fps = capture.get(cv2.CAP_PROP_FPS)
    if fps <= 0:
        capture.release()
        raise RuntimeError("Source FPS unavailable; use a video with valid FPS metadata")
    step_ms = 1000.0 / min(fps, args.sample_fps)
    next_time_ms = 0.0
    prev_ts = -1
    index = 0
    count = 0
    opts = mp.tasks.vision.PoseLandmarkerOptions(
        base_options=mp.tasks.BaseOptions(model_asset_path=str(args.model)),
        running_mode=mp.tasks.vision.RunningMode.VIDEO,
        num_poses=1,
    )
    args.output.parent.mkdir(parents=True, exist_ok=True)
    try:
        with mp.tasks.vision.PoseLandmarker.create_from_options(opts) as landmarker, args.output.open("w", encoding="utf-8") as f:
            while True:
                ok, frame = capture.read()
                if not ok:
                    break
                # CFR approximation; for VFR prefer true presentation timestamps from PyAV.
                nominal_ms = (index / fps) * 1000.0
                index += 1
                if nominal_ms + 0.01 < next_time_ms:
                    continue
                next_time_ms += step_ms
                timestamp_ms = max(prev_ts + 1, int(round(nominal_ms)))
                prev_ts = timestamp_ms
                image = mp.Image(image_format=mp.ImageFormat.SRGB, data=cv2.cvtColor(frame, cv2.COLOR_BGR2RGB))
                pose_result = landmarker.detect_for_video(image, timestamp_ms)
                poses = pose_result.pose_landmarks
                landmark_data = []
                if poses:
                    landmark_data = [
                        {"x": float(p.x), "y": float(p.y), "z": float(p.z),
                         "visibility": float(p.visibility) if p.visibility is not None else 0.0,
                         "presence": float(p.presence) if p.presence is not None else 0.0}
                        for p in poses[0]
                    ]
                height, width = frame.shape[:2]
                f.write(json.dumps({"timestamp_ms": timestamp_ms, "width": width, "height": height, "landmarks": landmark_data}) + "\n")
                count += 1
    finally:
        capture.release()
    print(f"Wrote {count} pose frames to {args.output}")


if __name__ == "__main__":
    main()
