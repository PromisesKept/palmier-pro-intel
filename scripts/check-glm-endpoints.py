#!/usr/bin/env python3
import argparse
import base64
import json
import os
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
import wave
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CONFIG_PATH = ROOT / ".glm"
HTTPS_PREFIX = "https://"
JSON_CONTENT_TYPE = "application/json"
DEFAULT_TEXT_MODEL = "glm-5.2"
DEFAULT_VISION_MODEL = "glm-5v-turbo"
PING_TOOL_PROMPT = "Call ping_tool with value ok."
PING_TOOL_DESCRIPTION = "Returns a ping value."

DEFAULTS = {
    "anthropic_endpoint": "https://api.z.ai/api/anthropic/v1/messages",
    "chat_endpoint": "https://api.z.ai/api/paas/v4/chat/completions",
    "image_endpoint": "https://api.z.ai/api/paas/v4/images/generations",
    "video_endpoint": "https://api.z.ai/api/paas/v4/videos/generations",
    "video_result_endpoint": "https://api.z.ai/api/paas/v4/async-result/{id}",
    "asr_endpoint": "https://api.z.ai/api/paas/v4/audio/transcriptions",
}

KEY_NAMES = (
    "GLM_API_KEY",
    "ZHIPU_API_KEY",
    "ZAI_API_KEY",
    "Z_AI_API_KEY",
    "ZAI_KEY",
    "Z_AI_KEY",
    "ZAI_TOKEN",
    "ZHIPU_KEY",
    "ZHIPU_TOKEN",
    "BIGMODEL_API_KEY",
    "BIGMODEL_KEY",
    "TOKEN",
    "AUTH_TOKEN",
    "API_KEY",
)

ENDPOINT_ALIASES = {
    "anthropic_endpoint": (
        "GLM_ANTHROPIC_ENDPOINT",
        "ZAI_ANTHROPIC_ENDPOINT",
        "ANTHROPIC_ENDPOINT",
    ),
    "chat_endpoint": (
        "GLM_CHAT_ENDPOINT",
        "ZAI_CHAT_ENDPOINT",
        "CHAT_ENDPOINT",
    ),
    "image_endpoint": (
        "GLM_IMAGE_ENDPOINT",
        "ZAI_IMAGE_ENDPOINT",
        "IMAGE_ENDPOINT",
    ),
    "video_endpoint": (
        "GLM_VIDEO_ENDPOINT",
        "ZAI_VIDEO_ENDPOINT",
        "VIDEO_ENDPOINT",
        "VIDEO_GENERATE_ENDPOINT",
    ),
    "video_result_endpoint": (
        "GLM_VIDEO_RESULT_ENDPOINT",
        "ZAI_VIDEO_RESULT_ENDPOINT",
        "VIDEO_RESULT_ENDPOINT",
    ),
    "asr_endpoint": (
        "GLM_ASR_ENDPOINT",
        "ZAI_ASR_ENDPOINT",
        "ZHIPU_ASR_ENDPOINT",
        "ASR_ENDPOINT",
    ),
}


class CheckResult:
    def __init__(self, name, ok, detail):
        self.name = name
        self.ok = ok
        self.detail = detail


def fail(message):
    print(f"error: {message}", file=sys.stderr)
    raise SystemExit(1)


def remember_value(values, key, value):
    clean_key = key.strip()
    clean_value = value.strip().strip('"').strip("'")
    if clean_key and clean_value:
        values[clean_key] = clean_value
        values[clean_key.upper()] = clean_value


def parse_json_config(text):
    try:
        parsed = json.loads(text)
    except json.JSONDecodeError:
        return None
    if not isinstance(parsed, dict):
        return None
    values = {}
    for key, value in parsed.items():
        if value is not None:
            remember_value(values, str(key), str(value))
    return values


def split_assignment(line):
    if "=" in line:
        return line.split("=", 1)
    if ":" in line and not line.startswith(HTTPS_PREFIX):
        return line.split(":", 1)
    return None


def remember_url_alias(values, url):
    lower = url.lower()
    if "/anthropic/" in lower:
        values.setdefault("ANTHROPIC_ENDPOINT", url)
    elif "/chat/completions" in lower:
        values.setdefault("CHAT_ENDPOINT", url)
    elif "/videos/generations" in lower:
        values.setdefault("VIDEO_ENDPOINT", url)
    elif "/async-result" in lower:
        values.setdefault("VIDEO_RESULT_ENDPOINT", url)
    elif "/images/generations" in lower:
        values.setdefault("IMAGE_ENDPOINT", url)
    elif "/audio/transcriptions" in lower:
        values.setdefault("ASR_ENDPOINT", url)


def parse_text_config(text):
    values = {}
    bare_urls = []
    bare_tokens = []

    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#"):
            continue
        assignment = split_assignment(line)
        if assignment:
            remember_value(values, assignment[0], assignment[1])
        elif line.startswith(HTTPS_PREFIX):
            bare_urls.append(line)
        else:
            bare_tokens.append(line.strip().strip('"').strip("'"))

    if not any(values.get(name) for name in KEY_NAMES):
        candidates = [token for token in bare_tokens if len(token) >= 20 and not any(ch.isspace() for ch in token)]
        if candidates:
            values["API_KEY"] = candidates[0]

    for url in bare_urls:
        remember_url_alias(values, url)

    return values


def load_dot_glm(path):
    if not path.exists():
        fail(f"missing {path}")
    text = path.read_text(encoding="utf-8").strip()
    if not text:
        fail(f"{path} is empty")
    return parse_json_config(text) or parse_text_config(text)


def config_value(config, names):
    for name in names:
        value = os.environ.get(name) or config.get(name) or config.get(name.lower())
        if value and value.strip():
            return value.strip()
    return None


def endpoint(config, key):
    value = config_value(config, ENDPOINT_ALIASES[key])
    return value or DEFAULTS[key]


def config_model(config, name, default):
    return os.environ.get(name) or config.get(name) or default


def request_json(url, token, payload, extra_headers=None, timeout=60):
    body = json.dumps(payload, separators=(",", ":")).encode("utf-8")
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": JSON_CONTENT_TYPE,
        "Accept": JSON_CONTENT_TYPE,
    }
    if extra_headers:
        headers.update(extra_headers)
    request = urllib.request.Request(url, data=body, headers=headers, method="POST")
    return read_response(request, timeout=timeout)


def read_response(request, timeout=60):
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            raw = response.read()
            text = raw.decode("utf-8", errors="replace")
            return response.status, text, parse_json(text)
    except urllib.error.HTTPError as error:
        raw = error.read()
        text = raw.decode("utf-8", errors="replace")
        return error.code, text, parse_json(text)


def parse_json(text):
    try:
        return json.loads(text)
    except json.JSONDecodeError:
        return None


def request_multipart(url, token, fields, files, timeout=120):
    boundary = "----PalmierGLM" + uuid.uuid4().hex
    chunks = []
    for name, value in fields.items():
        chunks.append(f"--{boundary}\r\n".encode())
        chunks.append(f'Content-Disposition: form-data; name="{name}"\r\n\r\n'.encode())
        chunks.append(str(value).encode())
        chunks.append(b"\r\n")
    for name, path in files.items():
        data = Path(path).read_bytes()
        chunks.append(f"--{boundary}\r\n".encode())
        chunks.append(
            f'Content-Disposition: form-data; name="{name}"; filename="{Path(path).name}"\r\n'.encode()
        )
        chunks.append(b"Content-Type: audio/wav\r\n\r\n")
        chunks.append(data)
        chunks.append(b"\r\n")
    chunks.append(f"--{boundary}--\r\n".encode())
    body = b"".join(chunks)
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": f"multipart/form-data; boundary={boundary}",
        "Accept": JSON_CONTENT_TYPE,
    }
    request = urllib.request.Request(url, data=body, headers=headers, method="POST")
    return read_response(request, timeout=timeout)


def ok_or_detail(status, data, text):
    if 200 <= status < 300:
        return True, f"HTTP {status}"
    if isinstance(data, dict):
        message = data.get("message") or data.get("error") or data.get("msg")
        if isinstance(message, dict):
            message = message.get("message") or json.dumps(message, ensure_ascii=False)
        if message:
            return False, f"HTTP {status}: {str(message)[:220]}"
    return False, f"HTTP {status}: {text[:220].replace(chr(10), ' ')}"


def check_anthropic(config, token):
    url = endpoint(config, "anthropic_endpoint")
    payload = {
        "model": config_model(config, "ANTHROPIC_MODEL", DEFAULT_TEXT_MODEL),
        "max_tokens": 64,
        "stream": False,
        "system": "Reply with exactly: ok",
        "messages": [{"role": "user", "content": [{"type": "text", "text": "ping"}]}],
    }
    headers = {"x-api-key": token, "anthropic-version": "2023-06-01"}
    status, text, data = request_json(url, token, payload, headers)
    ok, detail = ok_or_detail(status, data, text)
    return CheckResult("anthropic_messages", ok, f"{detail}; endpoint={url}")


def anthropic_content_blocks(data):
    if not isinstance(data, dict):
        return []
    content = data.get("content")
    return content if isinstance(content, list) else []


def anthropic_ping_tool():
    return {
        "name": "ping_tool",
        "description": PING_TOOL_DESCRIPTION,
        "input_schema": {
            "type": "object",
            "properties": {"value": {"type": "string"}},
            "required": ["value"],
        },
    }


def openai_ping_tool():
    return {
        "type": "function",
        "function": {
            "name": "ping_tool",
            "description": PING_TOOL_DESCRIPTION,
            "parameters": {
                "type": "object",
                "properties": {"value": {"type": "string"}},
                "required": ["value"],
            },
        },
    }


def check_anthropic_tool(config, token):
    url = endpoint(config, "anthropic_endpoint")
    model = config_model(config, "ANTHROPIC_MODEL", DEFAULT_TEXT_MODEL)
    payload = {
        "model": model,
        "max_tokens": 256,
        "stream": False,
        "system": "Use tools when asked.",
        "tools": [anthropic_ping_tool()],
        "messages": [{"role": "user", "content": [{"type": "text", "text": PING_TOOL_PROMPT}]}],
    }
    headers = {"x-api-key": token, "anthropic-version": "2023-06-01"}
    status, text, data = request_json(url, token, payload, headers)
    ok, detail = ok_or_detail(status, data, text)
    tool_ok = any(block.get("type") == "tool_use" for block in anthropic_content_blocks(data))
    suffix = "; tool_use=present" if tool_ok else "; tool_use=not_confirmed"
    return CheckResult("anthropic_tool_call", ok and tool_ok, f"{detail}{suffix}; model={model}; endpoint={url}")


def check_anthropic_stream_tool(config, token):
    url = endpoint(config, "anthropic_endpoint")
    model = config_model(config, "ANTHROPIC_MODEL", DEFAULT_TEXT_MODEL)
    payload = {
        "model": model,
        "max_tokens": 256,
        "stream": True,
        "system": "Use tools when asked.",
        "tools": [anthropic_ping_tool()],
        "messages": [{"role": "user", "content": [{"type": "text", "text": PING_TOOL_PROMPT}]}],
    }
    headers = {"x-api-key": token, "anthropic-version": "2023-06-01", "Accept": "text/event-stream"}
    status, text, data = request_json(url, token, payload, headers)
    ok, detail = ok_or_detail(status, data, text)
    saw_tool = "\"type\":\"tool_use\"" in text or "\"type\": \"tool_use\"" in text
    saw_stop = "\"stop_reason\":\"tool_use\"" in text or "\"stop_reason\": \"tool_use\"" in text
    suffix = "; streaming_tool_use=present" if saw_tool and saw_stop else "; streaming_tool_use=not_confirmed"
    return CheckResult("anthropic_stream_tool", ok and saw_tool and saw_stop, f"{detail}{suffix}; model={model}; endpoint={url}")


def check_anthropic_vision(config, token):
    url = endpoint(config, "anthropic_endpoint")
    model = config_model(config, "ANTHROPIC_VISION_MODEL", config_model(config, "VISION_MODEL", DEFAULT_VISION_MODEL))
    image_data = tiny_png_data_url().split(",", 1)[1]
    payload = {
        "model": model,
        "max_tokens": 128,
        "stream": False,
        "messages": [{
            "role": "user",
            "content": [
                {"type": "image", "source": {"type": "base64", "media_type": "image/png", "data": image_data}},
                {"type": "text", "text": "What is the dominant color? Reply briefly."},
            ],
        }],
    }
    headers = {"x-api-key": token, "anthropic-version": "2023-06-01"}
    status, text, data = request_json(url, token, payload, headers)
    ok, detail = ok_or_detail(status, data, text)
    text_ok = any(block.get("type") == "text" and block.get("text") for block in anthropic_content_blocks(data))
    suffix = "; text_response=present" if text_ok else "; text_response=not_confirmed"
    return CheckResult("anthropic_vision_image", ok and text_ok, f"{detail}{suffix}; model={model}; endpoint={url}")


def check_anthropic_tool_result_vision(config, token):
    url = endpoint(config, "anthropic_endpoint")
    model = config_model(config, "ANTHROPIC_VISION_MODEL", config_model(config, "VISION_MODEL", DEFAULT_VISION_MODEL))
    image_data = tiny_png_data_url().split(",", 1)[1]
    payload = {
        "model": model,
        "max_tokens": 128,
        "stream": False,
        "system": "Answer using the image returned by the tool result.",
        "tools": [anthropic_ping_tool()],
        "messages": [
            {"role": "user", "content": [{"type": "text", "text": "Inspect the returned frame."}]},
            {"role": "assistant", "content": [{"type": "tool_use", "id": "toolu_test", "name": "ping_tool", "input": {"value": "ok"}}]},
            {"role": "user", "content": [{
                "type": "tool_result",
                "tool_use_id": "toolu_test",
                "content": [
                    {"type": "image", "source": {"type": "base64", "media_type": "image/png", "data": image_data}},
                    {"type": "text", "text": "This frame is a one-pixel test image. What dominant color do you see?"},
                ],
            }]},
        ],
    }
    headers = {"x-api-key": token, "anthropic-version": "2023-06-01"}
    status, text, data = request_json(url, token, payload, headers)
    ok, detail = ok_or_detail(status, data, text)
    response_text = " ".join(
        str(block.get("text", ""))
        for block in anthropic_content_blocks(data)
        if block.get("type") == "text"
    ).lower()
    saw_color = any(word in response_text for word in ("white", "gray", "grey", "black", "transparent"))
    suffix = "; tool_result_image_read=likely" if saw_color else "; tool_result_image_read=not_confirmed"
    return CheckResult("anthropic_tool_result_vision", ok and saw_color, f"{detail}{suffix}; model={model}; endpoint={url}")


def check_chat_tool(config, token):
    url = endpoint(config, "chat_endpoint")
    model = config_model(config, "CHAT_MODEL", DEFAULT_TEXT_MODEL)
    payload = {
        "model": model,
        "messages": [{"role": "user", "content": PING_TOOL_PROMPT}],
        "tools": [openai_ping_tool()],
        "tool_choice": "auto",
        "stream": False,
        "temperature": 0.1,
    }
    status, text, data = request_json(url, token, payload)
    ok, detail = ok_or_detail(status, data, text)
    tool_ok = False
    if ok and isinstance(data, dict):
        choices = data.get("choices") or []
        if choices:
            message = choices[0].get("message") or {}
            tool_ok = bool(message.get("tool_calls"))
    suffix = "; tool_calls=present" if tool_ok else "; tool_calls=not_confirmed"
    return CheckResult("chat_tool_call", ok and tool_ok, f"{detail}{suffix}; model={model}; endpoint={url}")


def tiny_png_data_url():
    png = base64.b64decode(
        "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/p9sAAAAASUVORK5CYII="
    )
    return "data:image/png;base64," + base64.b64encode(png).decode("ascii")


def check_vision(config, token):
    url = endpoint(config, "chat_endpoint")
    model = config_model(config, "VISION_MODEL", DEFAULT_VISION_MODEL)
    payload = {
        "model": model,
        "messages": [{
            "role": "user",
            "content": [
                {"type": "image_url", "image_url": {"url": tiny_png_data_url()}},
                {"type": "text", "text": "What is the dominant color? Reply briefly."},
            ],
        }],
        "stream": False,
        "temperature": 0.1,
    }
    status, text, data = request_json(url, token, payload)
    ok, detail = ok_or_detail(status, data, text)
    return CheckResult("vision_image_input", ok, f"{detail}; model={model}; endpoint={url}")


def check_image(config, token):
    url = endpoint(config, "image_endpoint")
    model = config_model(config, "IMAGE_MODEL", "glm-image")
    payload = {
        "model": model,
        "prompt": "A single neutral gray square icon on a white background.",
        "size": config.get("IMAGE_SIZE", "1024x1024"),
        "quality": config.get("IMAGE_QUALITY", "standard"),
    }
    status, text, data = request_json(url, token, payload, timeout=180)
    ok, detail = ok_or_detail(status, data, text)
    url_ok = False
    if ok and isinstance(data, dict):
        images = data.get("data") or []
        url_ok = bool(images and images[0].get("url"))
    suffix = "; result_url=present" if url_ok else "; result_url=missing"
    return CheckResult("image_generation", ok and url_ok, f"{detail}{suffix}; model={model}; endpoint={url}")


def check_video(config, token, poll_seconds):
    url = endpoint(config, "video_endpoint")
    result_template = endpoint(config, "video_result_endpoint")
    model = config_model(config, "VIDEO_MODEL", "cogvideox-3")
    payload = {
        "model": model,
        "prompt": "A static gray square icon on a white background, minimal motion.",
        "quality": config.get("VIDEO_QUALITY", "speed"),
        "with_audio": False,
        "size": config.get("VIDEO_SIZE", "1280x720"),
        "fps": int(config.get("VIDEO_FPS", "30")),
        "duration": int(config.get("VIDEO_DURATION", "5")),
        "request_id": "palmier-" + uuid.uuid4().hex[:16],
    }
    status, text, data = request_json(url, token, payload, timeout=120)
    ok, detail = ok_or_detail(status, data, text)
    if not ok or not isinstance(data, dict) or not data.get("id"):
        return CheckResult("video_generation", False, f"{detail}; endpoint={url}")
    task_id = data["id"]
    deadline = time.time() + poll_seconds
    last_status = data.get("task_status", "PROCESSING")
    while time.time() < deadline:
        result_url = result_template.replace("{id}", urllib.parse.quote(str(task_id)))
        request = urllib.request.Request(result_url, headers={"Authorization": f"Bearer {token}"}, method="GET")
        status, text, data = read_response(request, timeout=60)
        ok, detail = ok_or_detail(status, data, text)
        if not ok or not isinstance(data, dict):
            return CheckResult("video_generation", False, f"{detail}; result_endpoint={result_url}")
        last_status = data.get("task_status", last_status)
        if last_status == "SUCCESS":
            videos = data.get("video_result") or []
            has_url = bool(videos and videos[0].get("url"))
            suffix = "; result_url=present" if has_url else "; result_url=missing"
            return CheckResult("video_generation", has_url, f"HTTP {status}; status=SUCCESS{suffix}; model={model}")
        if last_status == "FAIL":
            return CheckResult("video_generation", False, f"HTTP {status}; status=FAIL; model={model}")
        time.sleep(8)
    return CheckResult("video_generation", False, f"timeout waiting for task {task_id}; last_status={last_status}; model={model}")


def make_silence_wav(path):
    sample_rate = 16000
    frames = b"\x00\x00" * sample_rate
    with wave.open(str(path), "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(sample_rate)
        wav.writeframes(frames)


def check_asr(config, token):
    url = endpoint(config, "asr_endpoint")
    with tempfile.TemporaryDirectory(prefix="palmier-glm-asr-") as temp:
        audio = Path(config.get("ASR_TEST_AUDIO", ""))
        if not audio.is_file():
            audio = Path(temp) / "silence.wav"
            make_silence_wav(audio)
        status, text, data = request_multipart(
            url,
            token,
            fields={"model": config.get("ASR_MODEL", "glm-asr-2512"), "stream": "false"},
            files={"file": audio},
        )
    ok, detail = ok_or_detail(status, data, text)
    text_present = isinstance(data, dict) and isinstance(data.get("text"), str)
    has_word_times = False
    if isinstance(data, dict):
        serialized = json.dumps(data, ensure_ascii=False).lower()
        has_word_times = "start" in serialized and "end" in serialized and "word" in serialized
    suffix = "; text_field=present" if text_present else "; text_field=missing"
    suffix += "; word_timestamps=maybe" if has_word_times else "; word_timestamps=not_observed"
    return CheckResult("asr_transcription", ok and text_present, f"{detail}{suffix}; endpoint={url}")


def print_results(results):
    failed = False
    for result in results:
        mark = "PASS" if result.ok else "FAIL"
        print(f"{mark} {result.name}: {result.detail}")
        failed = failed or not result.ok
    return 1 if failed else 0


def is_secret_name(name):
    upper = name.upper()
    return any(part in upper for part in ("KEY", "TOKEN", "SECRET", "PASSWORD", "AUTH"))


def print_config_shape(config):
    print("Config fields:")
    for name in sorted(config):
        value = config[name]
        if is_secret_name(name):
            shown = f"<masked:{len(value)} chars>"
        elif value.startswith(HTTPS_PREFIX):
            shown = value
        else:
            shown = "<set>"
        print(f"  {name}={shown}")
    print("Resolved endpoints:")
    for key in DEFAULTS:
        print(f"  {key}={endpoint(config, key)}")


def main():
    parser = argparse.ArgumentParser(description="Check GLM/Z.ai endpoints from .glm without printing secrets.")
    parser.add_argument("--all", action="store_true", help="Run all checks, including image/video generation that may consume credits.")
    parser.add_argument("--no-video", action="store_true", help="Skip video generation even when --all is set.")
    parser.add_argument("--poll-seconds", type=int, default=240, help="Video polling timeout.")
    parser.add_argument("--show-config", action="store_true", help="Print config field names and endpoint URLs with secrets masked.")
    parser.add_argument("--anthropic-model", help="Override ANTHROPIC_MODEL for this run.")
    parser.add_argument("--anthropic-vision-model", help="Override ANTHROPIC_VISION_MODEL for this run.")
    parser.add_argument("--chat-model", help="Override CHAT_MODEL for this run.")
    args = parser.parse_args()

    config = load_dot_glm(CONFIG_PATH)
    if args.anthropic_model:
        config["ANTHROPIC_MODEL"] = args.anthropic_model
    if args.anthropic_vision_model:
        config["ANTHROPIC_VISION_MODEL"] = args.anthropic_vision_model
    if args.chat_model:
        config["CHAT_MODEL"] = args.chat_model
    token = config_value(config, KEY_NAMES)
    if not token:
        fail(f"no API key found in {CONFIG_PATH}; expected one of {', '.join(KEY_NAMES)}")

    print(f"Loaded {CONFIG_PATH.name}; key is present and masked ({len(token)} chars).")
    if args.show_config:
        print_config_shape(config)
    results = [
        check_anthropic(config, token),
        check_anthropic_tool(config, token),
        check_anthropic_stream_tool(config, token),
        check_anthropic_vision(config, token),
        check_anthropic_tool_result_vision(config, token),
        check_chat_tool(config, token),
        check_vision(config, token),
        check_asr(config, token),
    ]
    if args.all:
        results.append(check_image(config, token))
        if not args.no_video:
            results.append(check_video(config, token, max(30, args.poll_seconds)))

    raise SystemExit(print_results(results))


if __name__ == "__main__":
    main()