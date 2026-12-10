"""ThenicsAI exercise framing + simple two-threshold rep counter.

No ML inference, camera capture, storage, or UI code in this module.
Input is a pose record with timestamp_ms, width, height, and 33 MediaPipe landmarks.
Thresholds are illustrative; calibrate against human-labeled exercise sequences.
"""
from __future__ import annotations
from dataclasses import dataclass
from math import acos, degrees, hypot, isfinite
from typing import Any, Optional

# MediaPipe Pose Landmarker 33-landmark convention
SIDE_JOINTS = {
    "push_up": {"left": (11, 13, 15, 23, 25, 27), "right": (12, 14, 16, 24, 26, 28)},
    "squat": {"left": (11, 23, 25, 27), "right": (12, 24, 26, 28)},
}
ANGLE_TRIPLETS = {
    "push_up": {"left": (11, 13, 15), "right": (12, 14, 16)},
    "squat": {"left": (23, 25, 27), "right": (24, 26, 28)},
}


def _landmark(landmarks: list[dict], index: int) -> Optional[dict]:
    if index >= len(landmarks):
        return None
    p = landmarks[index]
    if not isinstance(p, dict):
        return None
    try:
        return p if all(isfinite(float(p[k])) for k in ("x", "y")) else None
    except (ValueError, TypeError, KeyError):
        return None


def _confidence(p: dict) -> float:
    # Absence of scores is treated as *unknown*, never as perfect confidence.
    if "visibility" not in p or "presence" not in p:
        return 0.0
    try:
        return min(float(p["visibility"]), float(p["presence"]))
    except (TypeError, ValueError):
        return 0.0


def joint_angle(a: dict, b: dict, c: dict, width: int, height: int) -> Optional[float]:
    """2D angle at b (degrees) using aspect-ratio-correct pixel coordinates."""
    ax, ay = (float(a["x"]) - float(b["x"])) * width, (float(a["y"]) - float(b["y"])) * height
    cx, cy = (float(c["x"]) - float(b["x"])) * width, (float(c["y"]) - float(b["y"])) * height
    length = hypot(ax, ay) * hypot(cx, cy)
    if length < 1e-8:
        return None
    cosine = max(-1.0, min(1.0, (ax * cx + ay * cy) / length))
    return degrees(acos(cosine))


@dataclass(frozen=True)
class FramingResult:
    status: str
    message: str
    side: Optional[str] = None


class FramingChecker:
    def __init__(self, exercise: str, min_confidence: float = 0.55, edge_margin: float = 0.025):
        if exercise not in SIDE_JOINTS:
            raise ValueError(f"Unsupported exercise: {exercise}")
        self.exercise = exercise
        self.min_confidence = min_confidence
        self.edge_margin = edge_margin

    def evaluate(self, landmarks: list[dict], preferred_side: Optional[str] = None) -> FramingResult:
        if not landmarks:
            return FramingResult("NO_POSE", "No person detected")
        all_sides = SIDE_JOINTS[self.exercise]
        # Use preferred side once the session has selected it, to prevent angle-side jitter.
        candidates = [preferred_side] if preferred_side in all_sides else ["left", "right"]
        qualities = []
        for side in candidates:
            joints = [_landmark(landmarks, i) for i in all_sides[side]]
            if any(p is None for p in joints):
                continue
            min_quality = min(_confidence(p) for p in joints)
            qualities.append((min_quality, side, joints))
        if not qualities:
            return FramingResult("TRACKING_UNRELIABLE", "Essential body landmarks missing")
        score, side, joints = max(qualities, key=lambda x: x[0])
        if score < self.min_confidence:
            return FramingResult("TRACKING_UNRELIABLE", "Key joints are obscured; adjust camera position", side)
        m = self.edge_margin
        if any(not (m <= float(p["x"]) <= 1 - m and m <= float(p["y"]) <= 1 - m) for p in joints):
            return FramingResult("REPOSITION", "Move back until the full exercise movement is in frame", side)
        span_x = max(float(p["x"]) for p in joints) - min(float(p["x"]) for p in joints)
        span_y = max(float(p["y"]) for p in joints) - min(float(p["y"]) for p in joints)
        if max(span_x, span_y) < 0.2:
            return FramingResult("REPOSITION", "Move closer or adjust the camera angle", side)
        return FramingResult("READY", "Body landmarks visible", side)


class AngleCycleCounter:
    """A streaming, debounced, angle-based rep counter.

    A repetition is counted only after confirmed TOP -> BOTTOM -> TOP,
    not from a single frame. A prolonged gap resets an unfinished cycle.
    """
    def __init__(self, exercise: str, *, dwell_samples: int = 2, min_rep_ms: int = 700, max_gap_ms: int = 700, ema_alpha: float = 0.65):
        if exercise not in ANGLE_TRIPLETS:
            raise ValueError(f"Unsupported exercise: {exercise}")
        # DEVELOPMENT HEURISTICS ONLY: tune on labeled data and camera orientation.
        self.top_threshold, self.bottom_threshold = {
            "push_up": (155.0, 105.0),
            "squat": (155.0, 115.0),
        }[exercise]
        self.dwell_samples = dwell_samples
        self.min_rep_ms = min_rep_ms
        self.max_gap_ms = max_gap_ms
        self.ema_alpha = ema_alpha
        self.count = 0
        self.state = "SEEK_TOP"
        self.pending = 0
        self.smoothed_angle: Optional[float] = None
        self.last_seen_ms: Optional[int] = None
        self.last_timestamp_ms: Optional[int] = None
        self.cycle_started_ms: Optional[int] = None

    def reset_unfinished(self) -> None:
        self.state, self.pending, self.smoothed_angle, self.cycle_started_ms = "SEEK_TOP", 0, None, None

    def update(self, angle: Optional[float], timestamp_ms: int) -> Optional[str]:
        if self.last_timestamp_ms is not None and timestamp_ms <= self.last_timestamp_ms:
            raise ValueError("Timestamps must increase strictly")
        self.last_timestamp_ms = timestamp_ms
        if self.last_seen_ms is not None and timestamp_ms - self.last_seen_ms > self.max_gap_ms:
            self.reset_unfinished()
        if angle is None or not isfinite(angle):
            return None
        self.last_seen_ms = timestamp_ms
        self.smoothed_angle = angle if self.smoothed_angle is None else self.ema_alpha * angle + (1 - self.ema_alpha) * self.smoothed_angle
        a = self.smoothed_angle
        if self.state == "SEEK_TOP":
            self.pending = self.pending + 1 if a >= self.top_threshold else 0
            if self.pending >= self.dwell_samples:
                self.state, self.pending = "TOP", 0
            return None
        if self.state == "TOP":
            self.pending = self.pending + 1 if a <= self.bottom_threshold else 0
            if self.pending >= self.dwell_samples:
                self.state, self.pending = "BOTTOM", 0
                self.cycle_started_ms = timestamp_ms
            return None
        if self.state == "BOTTOM":
            self.pending = self.pending + 1 if a >= self.top_threshold else 0
            if self.pending >= self.dwell_samples:
                self.state, self.pending = "TOP", 0
                if self.cycle_started_ms is not None and timestamp_ms - self.cycle_started_ms >= self.min_rep_ms:
                    self.count += 1
                    self.cycle_started_ms = None
                    return "REP_COMPLETED"
                self.cycle_started_ms = None
        return None


class MovementEngine:
    """Accept JSON-compatible pose records and emit JSON-compatible feedback."""
    def __init__(self, exercise: str):
        self.exercise = exercise
        self.framing = FramingChecker(exercise)
        self.counter = AngleCycleCounter(exercise)
        self.side: Optional[str] = None
        self.last_good_ms: Optional[int] = None

    def process(self, frame: dict[str, Any]) -> dict[str, Any]:
        ts = int(frame["timestamp_ms"])
        width, height = int(frame["width"]), int(frame["height"])
        if width <= 0 or height <= 0:
            raise ValueError("width and height must be positive")
        landmarks = frame.get("landmarks", [])
        evaluation = self.framing.evaluate(landmarks, self.side)
        angle = None
        if evaluation.status == "READY":
            if self.side is None:
                self.side = evaluation.side
            indices = ANGLE_TRIPLETS[self.exercise][self.side]
            points = [_landmark(landmarks, i) for i in indices]
            if all(p is not None for p in points):
                angle = joint_angle(*points, width=width, height=height)
            self.last_good_ms = ts
        elif self.last_good_ms is not None and ts - self.last_good_ms > self.counter.max_gap_ms:
            self.side = None  # Reacquire camera side after sustained loss.
        event = self.counter.update(angle, ts)
        status = event or evaluation.status
        return {
            "timestamp_ms": ts,
            "exercise": self.exercise,
            "status": status,
            "message": "Repetition completed" if event else evaluation.message,
            "side": self.side,
            "angle_deg": round(angle, 2) if angle is not None else None,
            "smoothed_angle_deg": round(self.counter.smoothed_angle, 2) if self.counter.smoothed_angle is not None else None,
            "phase": self.counter.state,
            "reps": self.counter.count,
        }
