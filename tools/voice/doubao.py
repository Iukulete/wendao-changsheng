"""Doubao TTS 2.0. One named original cue per request. Never called by the game."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import sys
import uuid
import wave
from urllib.error import HTTPError
from urllib.request import Request, HTTPRedirectHandler, build_opener

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2] / "assets" / "voice"
URL = "https://openspeech.bytedance.com/api/v3/tts/unidirectional"
LINES = json.loads((HERE / "lines.json").read_text(encoding="utf8"))
RATE = 24000
MODEL = "seed-tts-2.0"


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def payload(item):
    params = {"speaker": item["speaker"], "text": item["text"],
              "audio_params": {"format": "pcm", "sample_rate": RATE},
              "additions": json.dumps({"context_texts": [item["direction"]]}, ensure_ascii=False)}
    return json.dumps({"req_params": params}, ensure_ascii=False).encode()


def decode(stream):
    data = bytearray()
    for line in stream:
        if not line.strip():
            continue
        event = json.loads(line)
        code = event.get("code")
        if code == 20000000:
            break
        if code != 0:
            raise ValueError("speech service code %s" % (code if isinstance(code, int) else "invalid"))
        if event.get("data"):
            data.extend(base64.b64decode(event["data"], validate=True))
        if len(data) > RATE * 2 * 30:
            raise ValueError("cue exceeds 30s")
    if len(data) < RATE // 2 or len(data) % 2 or not any(data):
        raise ValueError("invalid PCM")
    return bytes(data)


def generate(name, submit=False):
    body = payload(LINES[name])
    digest = hashlib.sha256(MODEL.encode() + body).hexdigest()
    folder = ROOT / (name + "-" + digest[:16])
    target = folder / (name + ".wav")
    print(name, MODEL, digest[:16], len(LINES[name]["text"]), "characters")
    if target.is_file():
        print("cached", target)
        return
    if folder.exists():
        raise ValueError("Existing request without final audio. Check usage and request ID before retrying.")
    if not submit:
        print("Plan only. No API call.")
        return
    key = sys.stdin.readline().strip()
    if not key or not key.isascii() or not key.isprintable():
        raise ValueError("No voice key")
    rid = str(uuid.uuid4())
    headers = {"X-Api-Key": key, "X-Api-Resource-Id": MODEL, "X-Api-Request-Id": rid,
               "Content-Type": "application/json", "X-Control-Require-Usage-Tokens-Return": "*"}
    folder.mkdir(parents=True, exist_ok=False, mode=0o700)
    (folder / "request.json").write_text(json.dumps({"id": rid, "hash": digest, "model": MODEL}))
    print("request", rid, flush=True)
    with build_opener(NoRedirect).open(Request(URL, body, headers), timeout=50) as response:
        pcm = decode(response)
    (folder / "source.pcm").write_bytes(pcm)
    tmp = folder / "candidate.wav"
    with wave.open(str(tmp), "wb") as clip:
        clip.setparams((1, 2, RATE, 0, "NONE", ""))
        clip.writeframes(pcm)
    os.replace(tmp, target)
    print("saved", name, "duration", round(len(pcm)/(2*RATE), 3), "s", target)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("name", choices=list(LINES))
    parser.add_argument("--submit", action="store_true")
    args = parser.parse_args()
    try:
        generate(args.name, args.submit)
    except HTTPError as exc:
        sys.exit("Speech HTTP %d. Check the request ID, do not repeat." % exc.code)
    except ValueError as exc:
        sys.exit(str(exc) if type(exc) is ValueError else "Invalid audio response, check request ID.")
    except Exception as exc:
        sys.exit(type(exc).__name__ + ": check the existing request before retrying.")
