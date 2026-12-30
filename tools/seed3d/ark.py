"""Single-image Seed3D jobs. Only 'submit' may issue a POST."""
import argparse
import base64
import hashlib
import io
import json
import os
from pathlib import Path
import re
import sys
import tempfile
import time
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener
import zipfile

from PIL import Image

MODEL = "doubao-seed3d-2-0-260328"
API = "https://ark.cn-beijing.volces.com/api/v3/contents/generations/tasks"
ROOT = Path.home() / "GuizhouHarbor/assets/seed3d"
LIMIT = 512 * 1024**2


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args, **kwargs):
        return None


def failure(data, key):
    err = data.get("error") or {}
    message = f"{err.get('code', 'Ark')}: {err.get('message', '任务未完成')}"
    message = message.replace(key, "[redacted]") if key else message
    return re.sub(r"https?://\S+|data:\S+", "[url]", message)[:360]


def api(key, path="", body=None):
    req = Request(API + path, data=json.dumps(body).encode() if body else None,
                  headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"})
    try:
        with build_opener(NoRedirect).open(req, timeout=90) as resp:
            return json.load(resp)
    except HTTPError as exc:
        try:
            detail = failure(json.loads(exc.read(65536)), key)
        except (ValueError, AttributeError, TypeError):
            detail = "请求失败"
        raise RuntimeError(f"HTTP {exc.code} {detail}") from None
    except (OSError, ValueError) as exc:
        raise RuntimeError(f"方舟响应不确定 ({type(exc).__name__})，请核对任务记录，勿重复提交") from None


def prepare(image, level):
    if image.stat().st_size >= 30_000_000:
        raise ValueError("参考图应小于 30 MB")
    data = image.read_bytes()
    with Image.open(io.BytesIO(data)) as im:
        w, h = im.size
        if not (im.format in {"PNG", "JPEG", "WEBP"} and 300 <= min(w, h)
                and max(w, h) <= 6000 and 0.4 <= w / h <= 2.5):
            raise ValueError("请使用单张 PNG/JPEG/WebP，边长 300–6000，宽高比 0.4–2.5")
        if getattr(im, "is_animated", False):
            raise ValueError("请提供静态参考图")
        mime = Image.MIME[im.format]
        im.verify()
    digest = hashlib.sha256(data).hexdigest()
    spec = {"model": MODEL, "level": level, "format": "glb", "sha256": digest}
    payload = {"model": MODEL, "content": [
        {"type": "text", "text": f"--subdivisionlevel {level} --fileformat glb"},
        {"type": "image_url", "image_url": {"url": f"data:{mime};base64," + base64.b64encode(data).decode()}}
    ]}
    return spec, payload


def check_id(value):
    if not isinstance(value, str) or not re.fullmatch(r"[a-zA-Z0-9_-]{1,180}", value):
        raise ValueError("任务 ID 无效，请核对方舟记录")
    return value


def submit(root, key, spec, payload):
    root.mkdir(mode=0o700, parents=True, exist_ok=True)
    name = hashlib.sha256(json.dumps(spec, sort_keys=True).encode()).hexdigest()
    ledger = root / (name + ".json")
    try:
        with ledger.open("x", encoding="utf8") as f:
            json.dump(spec, f)
            f.flush()
            os.fsync(f.fileno())
    except FileExistsError:
        previous = json.loads(ledger.read_text())
        if "id" not in previous:
            raise RuntimeError(f"上次提交状态不确定，已阻止重复 POST。核对后台后按 ID 续查。记录 {ledger}")
        return check_id(previous["id"])
    result = api(key, body=payload)
    if result.get("error"):
        raise RuntimeError(failure(result, key))
    task = check_id(result.get("id"))
    print("已创建", task, flush=True)
    pending = ledger.with_suffix(".tmp")
    pending.write_text(json.dumps(dict(spec, id=task)), encoding="utf8")
    pending.replace(ledger)
    return task


def store_stream(src, target):
    with tempfile.NamedTemporaryFile(dir=target.parent, delete=False) as out:
        tmp = Path(out.name)
        try:
            total = 0
            while chunk := src.read(1024**2):
                total += len(chunk)
                if total > LIMIT:
                    raise ValueError("文件超过单资产保护上限 512 MiB")
                out.write(chunk)
            out.close()
            tmp.replace(target)
        finally:
            tmp.unlink(missing_ok=True)


def extract(archive):
    # Never use paths supplied by the archive. Preserve the entire raw ZIP.
    output = archive.parent / "source.glb"
    with zipfile.ZipFile(archive) as z:
        models = [i for i in z.infolist() if i.filename.lower().endswith(".glb") and not i.is_dir()]
        if len(models) != 1 or models[0].file_size > LIMIT:
            raise ValueError("ZIP 中 GLB 数量或大小异常，已保留原包供检查")
        with z.open(models[0]) as f:
            if f.read(4) != b"glTF":
                raise ValueError("GLB 文件头错误")
            f.seek(0)
            store_stream(f, output)
    return output


def download(url, archive):
    if not isinstance(url, str) or urlsplit(url).scheme != "https":
        raise ValueError("缺少有效的 HTTPS 下载链接")
    # No API authorization is ever attached to the signed download.
    pending = archive.with_suffix(".part")
    try:
        with build_opener(NoRedirect).open(url, timeout=120) as f:
            store_stream(f, pending)
        if not zipfile.is_zipfile(pending):
            raise RuntimeError("下载包不完整，使用原任务 ID 续查")
        pending.replace(archive)
    except (URLError, TimeoutError) as exc:
        code = getattr(exc, "code", type(exc).__name__)
        raise RuntimeError(f"下载失败 ({code})，请按原 ID 续查") from None
    finally:
        pending.unlink(missing_ok=True)


def resume(root, key, task, timeout=1800):
    folder = root / check_id(task)
    folder.mkdir(parents=True, mode=0o700, exist_ok=True)
    archive = folder / "source.zip"
    if archive.exists():
        return extract(archive)
    end = time.monotonic() + timeout
    while True:
        result = api(key, "/" + task)
        status = result.get("status")
        print(task, status, flush=True)
        if status == "succeeded":
            download(result["content"]["file_url"], archive)
            return extract(archive)
        if status not in {"queued", "running"}:
            raise RuntimeError(failure(result, key))
        if time.monotonic() >= end:
            raise RuntimeError(f"查询超时，使用 resume {task} 续查")
        time.sleep(10)


def main():
    os.umask(0o077)
    parser = argparse.ArgumentParser()
    parser.add_argument("--key-stdin", action="store_true", help="从受信任的 SSH 管道读取一次密钥")
    sub = parser.add_subparsers(dest="action", required=True)
    for cmd in ["plan", "submit"]:
        p = sub.add_parser(cmd)
        p.add_argument("image", type=Path)
        p.add_argument("--level", choices=["low", "medium", "high"], default="medium")
    sub.add_parser("resume").add_argument("id")
    args = parser.parse_args()
    key = (sys.stdin.readline(512) if args.key_stdin else os.environ.get("ARK_API_KEY", "")).strip()
    if args.action != "resume":
        spec, payload = prepare(args.image, args.level)
        print(json.dumps(spec))
        if args.action == "plan":
            print("Plan only. No API call.")
            return
    if not key:
        raise ValueError("当前进程未配置 ARK_API_KEY，未发送请求")
    task = args.id if args.action == "resume" else submit(ROOT, key, spec, payload)
    model = resume(ROOT, key, task)
    print(model)
    from mesh import audit
    print(json.dumps(audit(model), indent=2))


if __name__ == "__main__":
    try:
        main()
    except (KeyError, ValueError, OSError, RuntimeError, zipfile.BadZipFile) as e:
        raise SystemExit(str(e)) from None
