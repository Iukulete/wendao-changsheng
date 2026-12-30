"""Offline contract tests. Only run inside the 4090 project workspace."""
from pathlib import Path
import io
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

from PIL import Image

import ark


class TestJobs(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        png = self.root / "sample.png"
        Image.new("RGB", (320, 320)).save(png)
        self.spec, self.payload = ark.prepare(png, "high")

    @patch("ark.api")
    def test_single_post(self, api):
        api.return_value = {"id": "mock-01"}
        for _ in range(2):
            self.assertEqual(ark.submit(self.root, "fake", self.spec, self.payload), "mock-01")
        api.assert_called_once()
        self.assertEqual(self.payload["content"][0]["text"], "--subdivisionlevel high --fileformat glb")
        self.assertNotIn("base64", next(self.root.glob("*.json")).read_text())

    @patch("ark.api", side_effect=TimeoutError)
    def test_uncertain_post(self, api):
        with self.assertRaises(TimeoutError):
            ark.submit(self.root, "fake", self.spec, self.payload)
        with self.assertRaisesRegex(RuntimeError, "阻止重复"):
            ark.submit(self.root, "fake", self.spec, self.payload)
        api.assert_called_once()

    @patch("ark.api")
    def test_failed(self, api):
        api.return_value = {"status": "failed", "error": {"code": "bad", "message": "gone fake https://invalid.test/secret"}}
        with self.assertRaisesRegex(RuntimeError, r"bad: gone \[redacted\] \[url\]"):
            ark.resume(self.root, "fake", "mock-02")
        api.assert_called_once_with("fake", "/mock-02")

    @patch("ark.time.sleep")
    @patch("ark.download")
    @patch("ark.api")
    def test_poll_and_cache(self, api, download, sleep):
        api.side_effect = [{"status": "queued"}, {"status": "running"},
                           {"status": "succeeded", "content": {"file_url": "https://invalid.test/file"}}]
        def fixture(url, target):
            with ZipFile(target, "w") as z:
                z.writestr("../../escaped.glb", b"glTFdata")
        download.side_effect = fixture
        for _ in range(2):
            path = ark.resume(self.root, "fake", "mock-03")
            self.assertEqual(path, self.root / "mock-03/source.glb")
            self.assertEqual(path.read_bytes(), b"glTFdata")
        self.assertEqual(sleep.call_count, 2)
        self.assertEqual(api.call_count, 3)
        download.assert_called_once()

    def test_invalid_archive(self):
        archive = self.root / "source.zip"
        with ZipFile(archive, "w") as z:
            z.writestr("x.glb", b"glTF")
            z.writestr("y.glb", b"glTF")
        with self.assertRaises(ValueError):
            ark.extract(archive)
        with self.assertRaises(ValueError):
            ark.resume(self.root, "fake", "../invalid")

    @patch("ark.build_opener")
    def test_truncated_download(self, opener):
        opener.return_value.open.return_value = io.BytesIO(b"broken")
        archive = self.root / "source.zip"
        with self.assertRaisesRegex(RuntimeError, "不完整"):
            ark.download("https://invalid.test/file", archive)
        self.assertFalse(archive.exists())
        self.assertFalse(archive.with_suffix(".part").exists())


if __name__ == "__main__":
    unittest.main()
