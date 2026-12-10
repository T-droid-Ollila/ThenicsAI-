# ThenicsAI — Milestones 2–4 (Android-independent core)

A local research prototype for body-framing feedback, temporal exercise labeling and rep counting. The code here runs on your development computer and has **no Android UI and no cloud upload**. Camera capture and speech feedback can later call this engine using the same pose-record contract. No real videos or pretrained model weights are bundled.

## The three milestones

**2. Framing:** select a visible side, verify required landmarks' presence/visibility and normalized image position, return `READY`, `REPOSITION`, `NO_POSE` or `TRACKING_UNRELIABLE`.

**3. Labeling:** sample images only for review, but annotate the actual timeline in `annotations/segments_template.csv`. Each contiguous event uses start/end ms, exercise class, phase, rep id, subject/session, visibility and review status. Splits must be grouped by subject or recording session. Mixed-exercise videos require time interval boundaries first. Use `scripts/validate_annotations.py` after human entry.

**4. Counting:** turn reliable landmark frames into pixel-aspect-correct 2D joint angles, apply EMA smoothing, then use debounced TOP→BOTTOM→TOP transitions. Partial movements and long detection gaps do not increment the count. **The thresholds are unvalidated heuristics, NOT authoritative fitness standards.**

## Setup (PowerShell, from this folder)

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m unittest discover -s tests -v
```

No third-party dependencies are needed for core + tests. Try the fully synthetic fixture (not real fitness evidence) before using videos:

```powershell
python -m scripts.analyze_landmarks --input examples/SYNTHETIC_pushup_pose_frames.jsonl --exercise push_up --output data/synthetic_feedback.csv
```

The synthetic sequence should yield **one** rep completion. It is an engineering sanity check, not an accuracy evaluation. For local review and landmark extraction:

```powershell
python -m pip install opencv-python mediapipe
mkdir data\training_raw
python scripts/sample_frames.py --input data/training_raw --output data/review --sample-fps 2 --max-frames-per-video 150
python scripts/validate_annotations.py annotations/DEMO_ONLY_segments.csv
```

**Attention:** sparse samples cannot fully annotate video action boundaries. Review actual source videos and label start/end timestamps. Local training data may be recorded or processed with authorization; the final app's camera feed will not need to be uploaded.

## Extract landmarks (locally, for repeatable evaluation)

1. Download Google's official Pose Landmarker Lite model into `models/pose_landmarker_lite.task`:

`https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_lite/float16/1/pose_landmarker_lite.task`

2. Run (adapt the video filename):

```powershell
python scripts/extract_pose.py --video data/training_raw/pushup.mp4 --model models/pose_landmarker_lite.task --output data/pose_frames.jsonl --sample-fps 12
python -m scripts.analyze_landmarks --input data/pose_frames.jsonl --exercise push_up --output data/feedback.csv
```

The model computes **33 pose landmarks**, not action labels. Video sampling uses a constant-frame-rate approximation; if your source is variable frame rate, adapt the extractor to use source presentation timestamps (e.g. PyAV). Confidence can be missing or unreliable when occluded. Video-based model inference needs `VIDEO` mode and strictly increasing timestamps.

## Data contract

Each JSONL line for the analysis engine:

```json
{"timestamp_ms": 1234, "width": 1280, "height": 720, "landmarks": [ {"x": 0.25, "y": 0.3, "z": 0.0, "visibility": 0.97, "presence": 0.98}, "... 32 more landmarks in MediaPipe index order ..."]}
```

Missing pose: `"landmarks": []`. Landmark `x`,`y` are **normalized**; apply original image width and height when calculating angles. `visibility` and `presence` must be provided; if absent this engine treats quality as unknown rather than perfect.

Representative feedback record:

```json
{"timestamp_ms": 1240, "exercise": "push_up", "status": "READY", "message": "Body landmarks visible", "side": "left", "angle_deg": 161.2, "smoothed_angle_deg": 159.9, "phase": "TOP", "reps": 0}
```

This is not a measured real-video output. No labeled or unlabelled personal data is included in this package.

## Development cautions

- Default exercise is selected by user; there is no automatic class detection yet.
- Confidence and camera framing are not the same as correct exercise form.
- 2D joint angles depend on viewing angle, occlusion, and resolution; do not claim clinically validated form assessment.
- Lock one camera-visible body side through the repetition when feasible; this example resets side after sustained tracking loss.
- Avoid repeatedly announcing a cue on every frame; later Android text-to-speech should debounce event changes and include a cooldown.
- Evaluate per-repetition precision/recall, count error, time tolerance, and tracking failure rates against manually labeled videos; do not split frames from one subject/session across train and test.
- For Android, reimplement the same small state machine in Kotlin, or later consider a cross-platform native library; do not host it behind a live-video API by default.
- This archive does not select a public open-source license for your proprietary ThenicsAI core. Review third-party data/model licenses and contributor ownership before distribution.

## Next validation step

Human-label 5–10 short diverse push-up and squat sequences, including partial reps, occlusion, and framing failures. Compare `REP_COMPLETED` events to manually timed repetition completion boundaries and tune thresholds on *training* data only. `scripts/evaluate_reps.py` expects the **end of a HUMAN-REVIEWED `ascending` phase** to be the ground-truth completion timestamp for each distinct rep. Run it on a single video/session's feedback output:

```powershell
python scripts/evaluate_reps.py --labels annotations/your_reviewed_labels.csv --feedback data/feedback.csv --video-id pushup_001 --exercise push_up --tolerance-ms 350
```

The evaluator reports count absolute error and event precision/recall within a time tolerance. This evaluator does **not** assess exercise-form accuracy or clinical safety. Final results should use held-out subjects and sessions.
