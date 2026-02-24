#!/usr/bin/env python3
"""
Google Photos Takeout balancer - placeholder for custom implementation
"""
import sys
import argparse
import logging
import os

from pathlib import Path


def main():
    """Main entry point for the photo balancer"""
    parser = argparse.ArgumentParser(
        description="Balance Google Photos Takeout archives"
    )
    parser.add_argument(
        "-i", "--input",
        required=True,
        help="Input directory with extracted Google Photos"
    )
    parser.add_argument(
        "-o", "--output",
        required=True,
        help="Output directory for balanced photos"
    )
    parser.add_argument(
        "--log-level",
        default="INFO",
        choices=["DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"],
        help="Set the logging level (default: INFO)"
    )
    parser.add_argument(
        "-p", "--preserve-dirs",
        action="store_true",
        help="Preserve original directory structure when moving photos"
    )
    
    args = parser.parse_args()
    
    logging.basicConfig(
        level=getattr(logging, args.log_level),
        format="%(levelname)s: %(message)s"
    )

    input_dir = Path(args.input)
    output_dir = Path(args.output)
    
    if not input_dir.exists():
        logging.error(f"Error: Input directory not found: {input_dir}")
        return 1
    
    output_dir.mkdir(parents=True, exist_ok=True)
    logging.info(f"Balancing photos from [{input_dir}] to [{output_dir}] with preserve_dirs={args.preserve_dirs}")

    return move_all_photos(input_dir, output_dir, preserve_dirs=args.preserve_dirs)

def move_all_photos(input_dir: Path, output_dir: Path, preserve_dirs: bool = False) -> int:
    """Move all photos from input to output directory, optionally preserving directory structure"""
    image_extensions = [
        ".jpg", ".jpeg", ".png", ".webp", ".svg", ".gif",
        ".avif", ".heic", ".tiff", ".bmp", ".ico"
    ]

    input_dir_count = 0
    input_file_image_count = 0
    input_file_count = 0
    for dirpath, dirnames, filenames in os.walk(input_dir):
        dir_path = Path(dirpath)
        logging.debug(f"Processing directory: {dir_path} with {len(filenames)} files")
        
        input_dir_count += 1
        if preserve_dirs:
            rel_dir = dir_path.relative_to(input_dir)
            target_dir = output_dir / rel_dir
            target_dir.mkdir(parents=True, exist_ok=True)
        else:
            dir_count = 1
            target_dir = output_dir
        
        for filename in filenames:
            file_path = dir_path / filename
            if file_path.suffix.lower() in image_extensions:
                target = target_dir / filename
                file_path.rename(target)
                input_file_image_count += 1
            input_file_count += 1
    
    logging.info(f"Processed {input_dir_count} directories, {input_file_count} files, {input_file_image_count} image files")
    return 0

if __name__ == "__main__":
    sys.exit(main())
