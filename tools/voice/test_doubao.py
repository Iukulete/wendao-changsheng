"""Run without a key. No network, no real voices, no production files."""
import base64
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import wave
import doubao as d


class VoiceTests(unittest.TestCase):
    def test_audio_chunks(self):
        chunk = b"\x01\x00" * 6000
        data = base64.b64encode(chunk).decode()
        rows = [json.dumps(dict(code=0, data=data))] * 2 + ['{"code":20000000}']
        self.assertEqual(d.decode(rows), chunk * 2)

    def test_reject_error_silence_truncated(self):
        for stream in [[], ['{"code":401}'], ['{"code":0,"data":"//8="}'],
                       [json.dumps(dict(code=0, data=base64.b64encode(bytes(16000)).decode()))]]:
            with self.assertRaises(ValueError):
                d.decode(stream)

    def test_cache_and_pending(self):
        pcm = b"\x01\x00" * 12000
        body = json.dumps(dict(code=0, data=base64.b64encode(pcm).decode()))
        with tempfile.TemporaryDirectory() as tmp, patch.object(d, "ROOT", Path(tmp)), \
                patch.object(d, "build_opener") as net, patch.object(d.sys, "stdin", io.StringIO("test\n")):
            net.return_value.open.return_value = io.StringIO(body)
            d.generate("lamp")
            net.assert_not_called()
            d.generate("lamp", True)
            d.generate("lamp", True)
            net.assert_called_once()
            clip = next(Path(tmp).glob("*/lamp.wav"))
            with wave.open(str(clip)) as f:
                self.assertEqual(f.getframerate(), 24000)
                self.assertEqual(f.readframes(f.getnframes()), pcm)
            clip.unlink()
            with self.assertRaisesRegex(ValueError, "Existing request"):
                d.generate("lamp", True)
            net.assert_called_once()

    def test_cues_match_subtitles(self):
        folder = d.HERE.parents[1] / "view"
        sources = "".join((folder / p).read_text(encoding="utf8") for p in ("boat_home_hud.gd","strand_hud.gd"))
        for item in d.LINES.values():
            for sentence in item["text"].rstrip("。").split("。"):
                self.assertIn(sentence, sources)
            self.assertIn("context_texts", json.loads(json.loads(d.payload(item))["req_params"]["additions"]))


if __name__ == "__main__":
    unittest.main()
