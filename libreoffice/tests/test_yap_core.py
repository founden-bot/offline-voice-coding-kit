"""Unit tests for Yap Offline Dictation LibreOffice extension helpers."""

import json
import os
import sqlite3
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "pythonpath"))
import yap_core


class YapCoreTests(unittest.TestCase):
    def test_split_terms_deduplicates_and_cleans(self):
        self.assertEqual(
            yap_core.split_terms("DSGVO, Auftragsverarbeitung;\n  DSGVO \n § 203 StGB "),
            ["DSGVO", "Auftragsverarbeitung", "§ 203 StGB"],
        )

    def test_add_custom_words_preserves_existing_and_declined(self):
        with tempfile.TemporaryDirectory() as tmp:
            data_dir = Path(tmp)
            words_file = data_dir / "custom-words.json"
            words_file.write_text(
                json.dumps(
                    {
                        "words": [{"word": "Kowalczyk", "heard": ["Kovalchik"]}],
                        "declined": [{"word": "foo", "heard": "bar"}],
                    }
                ),
                encoding="utf-8",
            )
            added, skipped, total = yap_core.add_custom_words(
                data_dir, ["kowalczyk", "Nextcloud", "DSGVO"]
            )
            self.assertEqual(added, ["Nextcloud", "DSGVO"])
            self.assertEqual(skipped, ["kowalczyk"])
            self.assertEqual(total, 3)
            saved = json.loads(words_file.read_text(encoding="utf-8"))
            self.assertEqual(len(saved["words"]), 3)
            self.assertEqual(saved["words"][0]["heard"], ["Kovalchik"])
            self.assertEqual(saved["declined"], [{"word": "foo", "heard": "bar"}])
            if os.name == "posix":
                self.assertEqual(oct(words_file.stat().st_mode & 0o777), "0o600")

    def test_read_latest_dictation_reads_only_delivered(self):
        with tempfile.TemporaryDirectory() as tmp:
            data_dir = Path(tmp)
            hist_dir = data_dir / "dictation-history"
            hist_dir.mkdir(parents=True)
            db_path = hist_dir / "history.sqlite"
            conn = sqlite3.connect(db_path)
            conn.execute(
                "CREATE TABLE dictations (id INTEGER PRIMARY KEY, text TEXT, status TEXT, created_at INTEGER)"
            )
            conn.execute(
                "INSERT INTO dictations (text, status, created_at) VALUES (?, ?, ?)",
                ("Older dictation.", "inserted", 1000),
            )
            conn.execute(
                "INSERT INTO dictations (text, status, created_at) VALUES (?, ?, ?)",
                ("Newest delivered note.", "copied", 2000),
            )
            conn.execute(
                "INSERT INTO dictations (text, status, created_at) VALUES (?, ?, ?)",
                ("Cancelled draft.", "cancelled", 3000),
            )
            conn.commit()
            conn.close()
            self.assertEqual(yap_core.read_latest_dictation(data_dir), "Newest delivered note.")

    def test_transcriber_url_localizes(self):
        self.assertIn("/de/audio-to-text?", yap_core.transcriber_url("de_DE"))
        self.assertIn("/nl/audio-to-text?", yap_core.transcriber_url("nl_NL"))
        self.assertIn("yapapp.cc/audio-to-text?", yap_core.transcriber_url("en_US"))


if __name__ == "__main__":
    unittest.main()
