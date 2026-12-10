"""Preview five frames without loading image arrays into a large DataFrame."""

# Parse the manifest location from command-line options.
import argparse
# Work with the JPEG paths from the manifest.
from pathlib import Path
# Use OpenCV only to load selected JPEGs.
import cv2
# Use Matplotlib to display a five-frame gallery.
import matplotlib.pyplot as plt
# Use Pandas only on small CSV metadata, not full image arrays.
import pandas as pd


def preview(manifest: Path, n: int = 5) -> None:
    # Load file paths and timestamps (these are small text values).
    df = pd.read_csv(manifest)
    # Stop if the manifest contains no frames.
    if df.empty:
        raise ValueError("Manifest contains no frames")
    # Choose no more than five frames, or the number requested.
    sample_size = min(n, len(df))
    # Draw a reproducible random sample from the ENTIRE manifest.
    selected = df.sample(n=sample_size, random_state=42)
    # Sort by video ID and original frame index for readability.
    selected = selected.sort_values(["video_id", "frame_index"])
    # Create exactly one subplot for each selected frame.
    fig, axes = plt.subplots(1, sample_size, figsize=(4 * sample_size, 4))
    # Matplotlib gives one Axes rather than an array when n == 1.
    if sample_size == 1:
        axes = [axes]
    # Draw each selected image in its own subplot.
    for ax, (_, row) in zip(axes, selected.iterrows()):
        # Read the image written by the first script (BGR format).
        bgr = cv2.imread(str(row["image_path"]))
        # Stop if an image no longer exists on disk.
        if bgr is None:
            raise FileNotFoundError(row["image_path"])
        # Convert to RGB before passing to Matplotlib.
        rgb = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)
        # Display the selected video frame.
        ax.imshow(rgb)
        # Hide the coordinate axes.
        ax.axis("off")
        # Label the image with its video ID and original frame index.
        ax.set_title(f"{row['video_id']} · frame {row['frame_index']}")
    # Arrange subplots without overlapping titles.
    plt.tight_layout()
    # Display the preview window.
    plt.show()


if __name__ == "__main__":
    # Set up options for the preview script.
    parser = argparse.ArgumentParser(description="Preview sampled frames")
    # Choose either an unlabeled or labeled frame manifest.
    parser.add_argument("--manifest", default="data/frame_manifest.csv", type=Path)
    # Allow a custom number of images, defaulting to five.
    parser.add_argument("--n", default=5, type=int)
    # Parse supplied options into Python values.
    args = parser.parse_args()
    # Ensure at least one image was requested.
    if args.n < 1:
        parser.error("--n must be at least one")
    # Open the visual preview.
    preview(args.manifest, args.n)
