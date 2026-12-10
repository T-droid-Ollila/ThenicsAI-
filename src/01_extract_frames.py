"""Extract review frames and timestamps from local exercise videos using Ray Data.

This script deliberately performs NO pose estimation or facial analysis.

At ths point we extract frames for human review and labeling, not for automated model training.

"""

# Parse command-line arguments supplied from PowerShell.
import argparse
# Write a compact table describing the extracted frames.
import csv
# Work with portable Windows/Linux file paths.
from pathlib import Path

# OpenCV writes image files and handles color conversion.
import cv2
# NumPy represents the decoded video frame as an image array.
import numpy as np
# Ray Data decodes and samples frames from video files.
import ray
import os
from functools import partial
from PIL import Image

# Supported extensions for our local exercise recordings.
VIDEO_EXTENSIONS = {".mp4", ".mov", ".mkv", ".avi", ".webm"}


def find_videos(input_path: Path) -> list[Path]:
    """Return one video or all supported videos in a directory / sub-directorry."""

    # Process an explicit file directly, if given.
    if input_path.is_file():
        return [input_path]
    # Stop with an informative error if the directory does not exist.
    if not input_path.is_dir():
        raise FileNotFoundError(f"Cannot find: {input_path}")
    # Keep only supported, regular video files, sorted reproducibly.
    return sorted(p for p in input_path.iterdir()
                  if p.is_file() and p.suffix.lower() in VIDEO_EXTENSIONS)


def extract_frames(input_path: Path, output_dir: Path, sample_fps: int,
            max_width: int) -> None:
    """Save sampled RGB frames as JPEGs and create a CSV manifest."""
    # Prevent invalid sampling rates.
    if sample_fps <= 0:
        raise ValueError("--fps must be greater than zero")
    # Prevent invalid image dimensions.
    if max_width <= 0:
        raise ValueError("--max-width must be greater than zero")
    # Discover local source recordings.
    videos = find_videos(input_path)
    # Reject empty input folders rather than silently making an empty dataset.
    if not videos:
        raise ValueError("No supported videos found in the input directory")
    # Avoid filename collisions when multiple source files share a stem.
    ids = [p.stem for p in videos]
    if len(ids) != len(set(ids)):
        raise ValueError("Video filenames must have unique stems (e.g. pushup_01)")
    # Store the images in a dedicated frames directory.
    frames_root = output_dir / "frames"
    # Create frames folder and its parents if absent.
    frames_root.mkdir(parents=True, exist_ok=True)
    # Store only text metadata in the CSV; no image arrays enter Pandas.
    manifest_path = output_dir / "frame_manifest.csv"
    # Define each metadata field explicitly.
    columns = ["video_id", "source_path", "frame_index", "timestamp_sec",
               "image_path", "image_width", "image_height"]
    # Open the manifest once and close it automatically after processing.
    with manifest_path.open("w", newline="", encoding="utf-8") as file:
        # Construct a writer that uses named columns.
        writer = csv.DictWriter(file, fieldnames=columns)
        # Write column headings as the first row.
        writer.writeheader()
        # Process one recording at a time to limit memory pressure.
        for video_path in videos:
            # Use the source filename as a stable recording identifier.
            video_id = video_path.stem
            # Keep images from different videos in separate folders.
            video_output = frames_root / video_id
            # Create this video's image directory.
            video_output.mkdir(parents=True, exist_ok=True)
            # Ray decodes at an approximately sampled frame rate.
            dataset = ray.data.read_videos(
                str(video_path),
                fps=sample_fps,
                include_timestamps=True,
            )
            # Count how many frames we saved for the current video.
            saved_count = 0
            # Iterate one frame at a time, NOT with dataset.to_pandas().
            for row in dataset.iter_rows():
                # Preserve the original source-video frame index.
                frame_index = int(row["frame_index"])
                # Preserve the frame's decoder-provided timestamp in seconds.
                timestamp_sec = float(row["frame_timestamp"])
                # Convert Ray's RGB tensor to a contiguous uint8 array.
                rgb = np.ascontiguousarray(row["frame"], dtype=np.uint8)
                # Find the frame's original height and width.
                height, width = rgb.shape[:2]
                # Shrink wide frames without changing the aspect ratio.
                if width > max_width:
                    # Calculate the proportional output height.
                    new_height = round(height * max_width / width)
                    # Resize efficiently; INTER_AREA suits downscaling.
                    rgb = cv2.resize(rgb, (max_width, new_height),
                                     interpolation=cv2.INTER_AREA)
                # Convert RGB to BGR, the color order OpenCV expects for JPEG.
                bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
                # Include original frame index so filenames remain traceable.
                image_path = video_output / f"frame_{frame_index:07d}.jpg"
                # Save the frame to disk and ensure writing succeeded.
                if not cv2.imwrite(str(image_path), bgr):
                    raise OSError(f"Could not save image: {image_path}")
                # Retrieve the saved image dimensions.
                output_height, output_width = rgb.shape[:2]
                # Save a metadata row, not an entire image array.
                writer.writerow({
                    "video_id": video_id,
                    "source_path": str(video_path),
                    "frame_index": frame_index,
                    "timestamp_sec": f"{timestamp_sec:.6f}",
                    "image_path": str(image_path),
                    "image_width": output_width,
                    "image_height": output_height,
                })
                # Update the extracted-frame counter.
                saved_count += 1
            # Print a per-video summary.
            print(f"{video_id}: saved {saved_count} frames")
    # Show the user the location of the finished manifest.
    print(f"Manifest: {manifest_path}")


if __name__ == "__main__":
    # if not ray.init():
    ray.init()
    # # Define the command-line interface.
    # parser = argparse.ArgumentParser(description="Extract frames for labeling")
    # # Accept either one video file or a folder of videos.
    # parser.add_argument("--input", required=True, type=Path)
    # # Choose where to save images and metadata.
    # parser.add_argument("--output", default="data", type=Path)
    # # Set the review sampling rate (2 FPS by default).
    # parser.add_argument("--fps", default=2, type=int)
    # # Limit image width to avoid excessive disk use.
    # parser.add_argument("--max-width", default=640, type=int)
    # # Convert supplied command-line flags into Python values.
    # args = parser.parse_args()
    # # Run the video-to-frames pipeline.
    # extract_frames(args.input, args.output, args.fps, args.max_width)
    files = find_videos(Path("C:/ThenicsAI-/videos/videos/Back_workout"))
    while len(files) > 0:
        for file in files:
            print(f"Processing video: {file}")
            # view the video file to get the number of frames using OpenCV
            cap = cv2.VideoCapture(str(file))
            if not cap.isOpened():
                print(f"Error opening video file: {file}")
                continue
            frame_count = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
            print(f"Total frames in video: {frame_count}")
            cap.release()
        break





# At this we want to obtain the number of frames from our video samples bi using python then opencv
# making key considertions on aspects like optical flow which incorporates speed and direction of object and High batch processing
# throughoutput
# Understanding that our goal is not bounding boxes but rather motion detection which for our case would make us consider pose estimation.

# Further deveopment incorporates frme differencing to understand which frames have movement to cause the downstream model to be able to understand the motion of the object in the video
# Then we can use this information to create a more robust model for our downstream tasks.
# 1.Frame differencing
# 2. Optical flow
# 3. Pose estimation