#!/usr/bin/env python3
import json
import os
import tempfile
import urllib.error
import urllib.request
import uuid
import wave
from pathlib import Path


ENDPOINT = os.environ.get("WHISPER_SERVER_URL", "http://localhost:12017/v1/audio/transcriptions")
API_KEY = os.environ.get("WHISPER_SERVER_API_KEY") or os.environ.get("WHISPER_SERVER_TOKEN")
TEST_AUDIO = os.environ.get("WHISPER_SERVER_TEST_AUDIO") or os.environ.get("ASR_TEST_AUDIO")


def make_silence_wav(path):
    sample_rate = 16000
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(sample_rate)
        wav.writeframes(b"\x00\x00" * sample_rate)


def multipart_body(boundary, file_path):
    data = bytearray()
    fields = {"response_format": "verbose_json"}
    for name, value in fields.items():
        data.extend(f"--{boundary}\r\n".encode())
        data.extend(f'Content-Disposition: form-data; name="{name}"\r\n\r\n'.encode())
        data.extend(f"{value}\r\n".encode())
    data.extend(f"--{boundary}\r\n".encode())
    data.extend(f'Content-Disposition: form-data; name="file"; filename="{file_path.name}"\r\n'.encode())
    data.extend(b"Content-Type: audio/wav\r\n\r\n")
    data.extend(file_path.read_bytes())
    data.extend(f"\r\n--{boundary}--\r\n".encode())
    return bytes(data)


def main():
    with tempfile.TemporaryDirectory(prefix="palmier-whisper-server-") as temp:
        if TEST_AUDIO and Path(TEST_AUDIO).is_file():
            wav_path = Path(TEST_AUDIO)
        else:
            wav_path = Path(temp) / "silence.wav"
            make_silence_wav(wav_path)
        boundary = "----PalmierWhisperServerCheck" + uuid.uuid4().hex
        request = urllib.request.Request(
            ENDPOINT,
            data=multipart_body(boundary, wav_path),
            headers={
                "Content-Type": f"multipart/form-data; boundary={boundary}",
                "Accept": "application/json",
            },
            method="POST",
        )
        if API_KEY:
            request.add_header("Authorization", f"Bearer {API_KEY}")
        try:
            with urllib.request.urlopen(request, timeout=30) as response:
                text = response.read().decode("utf-8", errors="replace")
                payload = json.loads(text)
                segments = payload.get("segments") or []
                words = payload.get("words") or []
                print("WhisperServer check")
                print(f"  endpoint: {ENDPOINT}")
                print(f"  sample: {wav_path if TEST_AUDIO else 'generated silence'}")
                print(f"  status: HTTP {response.status}")
                print(f"  text_field: {'present' if 'text' in payload else 'missing'}")
                print(f"  segments: {len(segments)}")
                print(f"  words: {len(words)}")
                if len(words) == 0:
                    print("  note: word timestamps were not observed; remove_words needs words")
                return 0
        except urllib.error.HTTPError as error:
            body = error.read().decode("utf-8", errors="replace")
            print(f"FAIL HTTP {error.code}: {body[:300]}")
        except Exception as error:
            print(f"FAIL {type(error).__name__}: {error}")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())