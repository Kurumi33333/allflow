#!/usr/bin/env python3
import argparse
import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path


def load_dotenv(path: Path) -> dict[str, str]:
    data: dict[str, str] = {}
    if not path.exists():
        return data
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        data[key.strip()] = value.strip().strip('"').strip("'")
    return data


def build_headers(anon_key: str | None) -> dict[str, str]:
    headers = {
        "Content-Type": "application/json",
    }
    if anon_key:
        headers["apikey"] = anon_key
        headers["Authorization"] = f"Bearer {anon_key}"
    return headers


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Call Supabase Edge Function ai-parse for quick verification.",
    )
    parser.add_argument(
        "--text",
        default="明天下午三点开组会，周五前提交数据库作业到学习通。",
        help="Input text to parse.",
    )
    parser.add_argument(
        "--url",
        default="http://127.0.0.1:54321/functions/v1/ai-parse",
        help="Edge function URL.",
    )
    parser.add_argument(
        "--anon-key",
        default=None,
        help="Supabase anon key (optional for local no-jwt mode).",
    )
    parser.add_argument(
        "--timeout",
        type=int,
        default=45,
        help="HTTP timeout in seconds.",
    )
    parser.add_argument(
        "--dotenv",
        default="supabase/functions/.env",
        help="Optional .env file path.",
    )
    args = parser.parse_args()

    env_data = load_dotenv(Path(args.dotenv))
    anon_key = args.anon_key or env_data.get("SUPABASE_ANON_KEY")

    payload = {
        "text": args.text,
    }
    req = urllib.request.Request(
        args.url,
        data=json.dumps(payload).encode("utf-8"),
        headers=build_headers(anon_key),
        method="POST",
    )

    print(f"[ai-parse] POST {args.url}")
    print(f"[ai-parse] payload.text length = {len(args.text)}")

    try:
        with urllib.request.urlopen(req, timeout=args.timeout) as resp:
            status = resp.status
            body = resp.read().decode("utf-8", errors="replace")
    except urllib.error.HTTPError as e:
        body = e.read().decode("utf-8", errors="replace")
        print(f"[ai-parse] HTTP {e.code}")
        print(body)
        return 1
    except Exception as e:
        print(f"[ai-parse] request failed: {e}")
        return 2

    print(f"[ai-parse] HTTP {status}")
    try:
        parsed = json.loads(body)
        print(json.dumps(parsed, ensure_ascii=False, indent=2))
    except json.JSONDecodeError:
        print(body)

    if status != 200:
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

