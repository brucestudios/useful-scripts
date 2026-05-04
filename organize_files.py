#!/usr/bin/env python3
"""
organize_files.py - Organize files in a directory by file type

This script organizes files in a target directory into subdirectories
based on their file extensions or types.
"""

import os
import sys
import shutil
import argparse
from pathlib import Path
from collections import defaultdict

# Define file type categories
FILE_TYPES = {
    'Images': ['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.tiff', '.webp', '.svg', '.ico'],
    'Documents': ['.pdf', '.doc', '.docx', '.txt', '.rtf', '.odt', '.xls', '.xlsx', '.ppt', '.pptx', '.csv', '.md'],
    'Audio': ['.mp3', '.wav', '.flac', '.aac', '.ogg', '.wma', '.m4a', '.opus'],
    'Video': ['.mp4', '.avi', '.mkv', '.mov', '.wmv', '.flv', '.webm', '.m4v', '.mpg', '.mpeg'],
    'Archives': ['.zip', '.rar', '.7z', '.tar', '.gz', '.bz2', '.xz', '.iso'],
    'Code': ['.py', '.js', '.html', '.css', '.json', '.xml', '.yaml', '.yml', '.java', '.cpp', '.c', '.h', '.php', '.rb', '.go', '.rs', '.swift', '.kt'],
    'Executables': ['.exe', '.msi', '.deb', '.rpm', '.dmg', '.app', '.bin', '.run'],
    'Fonts': ['.ttf', '.otf', '.woff', '.woff2', '.eot'],
}

def get_file_category(file_path):
    """Determine the category of a file based on its extension."""
    extension = file_path.suffix.lower()
    for category, extensions in FILE_TYPES.items():
        if extension in extensions:
            return category
    return 'Others'

def organize_directory(source_dir, dry_run=False, verbose=False):
    """
    Organize files in source_dir into category subdirectories.
    
    Args:
        source_dir (Path): Directory to organize
        dry_run (bool): If True, only show what would be done
        verbose (bool): If True, print detailed information
    """
    source_path = Path(source_dir).resolve()
    
    if not source_path.exists():
        print(f"Error: Directory '{source_dir}' does not exist")
        return False
    
    if not source_path.is_dir():
        print(f"Error: '{source_dir}' is not a directory")
        return False
    
    # Get all files in the directory (not recursive)
    files = [f for f in source_path.iterdir() if f.is_file()]
    
    if not files:
        print("No files found to organize.")
        return True
    
    # Group files by category
    categorized = defaultdict(list)
    for file_path in files:
        category = get_file_category(file_path)
        categorized[category].append(file_path)
    
    # Show summary
    print(f"Found {len(files)} files to organize:")
    for category, file_list in categorized.items():
        print(f"  {category}: {len(file_list)} files")
    
    if dry_run:
        print("\n[DRY RUN] No changes made.")
        return True
    
    # Create category directories and move files
    moved_count = 0
    for category, file_list in categorized.items():
        if category == 'Others' and not file_list:
            continue
            
        category_dir = source_path / category
        if not category_dir.exists():
            if verbose:
                print(f"Creating directory: {category_dir}")
            category_dir.mkdir()
        
        for file_path in file_list:
            destination = category_dir / file_path.name
            
            # Handle filename conflicts
            counter = 1
            original_destination = destination
            while destination.exists():
                stem = original_destination.stem
                suffix = original_destination.suffix
                destination = category_dir / f"{stem}_{counter}{suffix}"
                counter += 1
            
            if verbose:
                print(f"Moving: {file_path.name} -> {category}/{destination.name}")
            
            try:
                shutil.move(str(file_path), str(destination))
                moved_count += 1
            except Exception as e:
                print(f"Error moving {file_path.name}: {e}")
    
    print(f"\nSuccessfully organized {moved_count} files.")
    return True

def main():
    parser = argparse.ArgumentParser(
        description="Organize files in a directory by file type",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  organize_files.py ~/Downloads
  organize_files.py /path/to/files --dry-run --verbose
  organize_files.py . --quiet
        """
    )
    
    parser.add_argument(
        'directory',
        nargs='?',
        default='.',
        help='Directory to organize (default: current directory)'
    )
    
    parser.add_argument(
        '--dry-run',
        action='store_true',
        help='Show what would be done without making changes'
    )
    
    parser.add_argument(
        '--verbose', '-v',
        action='store_true',
        help='Print detailed information'
    )
    
    parser.add_argument(
        '--quiet', '-q',
        action='store_true',
        help='Suppress non-essential output'
    )
    
    args = parser.parse_args()
    
    verbose = args.verbose and not args.quiet
    
    success = organize_directory(
        args.directory,
        dry_run=args.dry_run,
        verbose=verbose
    )
    
    sys.exit(0 if success else 1)

if __name__ == '__main__':
    main()