#!/usr/bin/env python3
import os
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def expand(value):
    return Path(os.path.expandvars(os.path.expanduser(value)))


def executable_candidates():
    values = []
    if os.environ.get("WHISPER_CPP_BINARY"):
        values.append(expand(os.environ["WHISPER_CPP_BINARY"]))
    values.extend([
        Path("/opt/homebrew/bin/whisper-cli"),
        Path("/usr/local/bin/whisper-cli"),
        Path("/usr/bin/whisper-cli"),
        ROOT / ".build/whisper.cpp/build/bin/whisper-cli",
        ROOT / "Vendor/whisper.cpp/build/bin/whisper-cli",
    ])
    return values


def model_candidates():
    values = []
    if os.environ.get("WHISPER_CPP_MODEL"):
        values.append(expand(os.environ["WHISPER_CPP_MODEL"]))
    support = Path.home() / "Library/Application Support/PalmierPro/Models/Whisper"
    values.extend([
        support / "ggml-large-v3-turbo.bin",
        support / "ggml-small.bin",
        support / "ggml-base.bin",
        Path.home() / ".cache/whisper.cpp/ggml-large-v3-turbo.bin",
        Path.home() / ".cache/whisper.cpp/ggml-small.bin",
        Path.home() / ".cache/whisper.cpp/ggml-base.bin",
    ])
    return values


def first_existing(paths, executable=False):
    for path in paths:
        if executable:
            if path.is_file() and os.access(path, os.X_OK):
                return path
        elif path.is_file():
            return path
    return None


def main():
    binary = first_existing(executable_candidates(), executable=True)
    model = first_existing(model_candidates())

    print("Whisper.cpp local transcription check")
    print(f"  binary: {binary if binary else 'missing'}")
    print(f"  model: {model if model else 'missing'}")
    if binary and model:
        print("PASS whisper.cpp runtime files are available")
        return 0
    print("FAIL set WHISPER_CPP_BINARY and WHISPER_CPP_MODEL, or install files in the default paths")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())