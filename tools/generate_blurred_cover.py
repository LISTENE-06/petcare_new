#!/usr/bin/env python3
"""
Generate a blurred first-frame cover image from a local video asset.

Defaults:
  - input:  entry/src/main/resources/rawfile/mock.mov
  - output: entry/src/main/resources/base/media/video_cover_blur.png

Requires ffmpeg to be installed and available on PATH. If ffmpeg is not found,
the script will exit with an instruction message.
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys


def ensure_parent_dir(path: str) -> None:
    parent = os.path.dirname(os.path.abspath(path))
    if parent and not os.path.exists(parent):
        os.makedirs(parent, exist_ok=True)


def ffmpeg_available(ffmpeg_bin: str | None = None) -> bool:
    if ffmpeg_bin:
        return os.path.exists(ffmpeg_bin)
    return shutil.which("ffmpeg") is not None


def run_ffmpeg_extract_and_blur(input_path: str, output_path: str, time_ms: int, ffmpeg_bin: str | None = None) -> None:
    # Convert ms to seconds for ffmpeg -ss
    ss = f"{time_ms/1000.0:.3f}"
    # Use gblur for gaussian blur if available; fallback to boxblur.
    # The pipeline: seek to time, grab 1 frame, scale reasonable size, blur, write png
    vf = "scale=640:-1,gblur=sigma=16"
    bin_name = ffmpeg_bin if ffmpeg_bin else "ffmpeg"
    cmd = [
        bin_name,
        "-y",
        "-ss", ss,
        "-i", input_path,
        "-frames:v", "1",
        "-vf", vf,
        output_path,
    ]
    try:
        subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    except subprocess.CalledProcessError as e:
        # Retry with boxblur if gblur not available in the build
        vf_fallback = "scale=640:-1,boxblur=10:1"
        cmd[-3] = vf_fallback
        subprocess.run(cmd, check=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate blurred first frame cover")
    parser.add_argument(
        "--input",
        default=os.path.join("entry", "src", "main", "resources", "rawfile", "mock.mov"),
        help="Input video path (default: entry/src/main/resources/rawfile/mock.mov)",
    )
    parser.add_argument(
        "--output",
        default=os.path.join("entry", "src", "main", "resources", "base", "media", "video_cover_blur.png"),
        help="Output image path (default: entry/src/main/resources/base/media/video_cover_blur.png)",
    )
    parser.add_argument(
        "--time-ms",
        type=int,
        default=0,
        help="Timestamp in milliseconds for the frame to extract (default: 0)",
    )
    parser.add_argument(
        "--ffmpeg",
        default="",
        help="Optional path to ffmpeg executable (if not on PATH)",
    )
    args = parser.parse_args()

    input_path = os.path.abspath(args.input)
    output_path = os.path.abspath(args.output)

    if not os.path.exists(input_path):
        print(f"[ERROR] Input not found: {input_path}")
        return 1

    ffmpeg_bin = args.ffmpeg.strip() or None
    if not ffmpeg_available(ffmpeg_bin):
        print("[ERROR] ffmpeg not found on PATH. Please install ffmpeg:")
        print("  Windows: choco install ffmpeg  或  scoop install ffmpeg")
        print("  macOS:   brew install ffmpeg")
        print("  Linux:   sudo apt-get install ffmpeg  (或对应发行版的包管理器)")
        return 2

    ensure_parent_dir(output_path)
    print(f"[INFO] Generating blurred cover from {input_path} -> {output_path}")
    run_ffmpeg_extract_and_blur(input_path, output_path, args.time_ms, ffmpeg_bin)
    print("[OK] Cover generated.")
    return 0


if __name__ == "__main__":
    sys.exit(main())