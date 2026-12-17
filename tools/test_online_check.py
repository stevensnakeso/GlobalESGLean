import unittest
from unittest.mock import patch

import online_source_check as checker


class Response:
    def __init__(self, status=200, url="https://example.org/doc", content_type="text/html", body=b"<html>document</html>"):
        self.status = status
        self.headers = {"Content-Type": content_type}
        self._url = url
        self._body = body
    def __enter__(self): return self
    def __exit__(self, *args): return False
    def geturl(self): return self._url
    def read(self, size=-1): return self._body[:size]


class OnlineCheckTests(unittest.TestCase):
    def test_six_mock_scenarios(self):
        cases = [
            ("login page", Response(body=b'<form><input type="password">Sign in</form>'), "unverified", "login/authentication"),
            ("maintenance", Response(body=b"Service unavailable: maintenance"), "maintenance-page", "maintenance marker"),
            ("redirect homepage", Response(url="https://example.org/", body=b"Welcome"), "unverified", "redirected to homepage"),
            ("empty response", Response(body=b""), "unverified", "empty response"),
            ("timeout", TimeoutError("timed out"), "unverified", "TimeoutError"),
            ("PDF sample", Response(content_type="application/pdf", body=b"%PDF-1.7 sample"), "target-document-readable", "PDF signature"),
        ]
        for label, mock_value, expected, reason in cases:
            with self.subTest(label=label):
                with patch.object(checker.urllib.request, "urlopen", side_effect=mock_value if isinstance(mock_value, Exception) else None, return_value=None if isinstance(mock_value, Exception) else mock_value):
                    result = checker.check_url("https://example.org/doc")
                self.assertEqual(result.classification, expected)
                self.assertIn(reason, result.reason)
                self.assertTrue(result.final_url)
                self.assertIn(result.status, ("200", "—"))

    def test_report_is_multiline_and_counts(self):
        import tempfile
        from pathlib import Path
        with tempfile.TemporaryDirectory() as tmp:
            target = Path(tmp) / "report.md"
            with patch.object(checker, "check_url", return_value=checker.Result("unverified", "—", "https://example.org/", "test reason")):
                totals = checker.generate_report(["https://one.test", "https://two.test"], target)
            text = target.read_text(encoding="utf-8")
            self.assertGreater(len(text.splitlines()), 5)
            self.assertIn("# Online official-source availability results", text)
            self.assertIn("| Source URL | Classification | Final URL | HTTP status | Reason |", text)
            self.assertEqual(sum(line.startswith("| https://") for line in text.splitlines()), 2)
            self.assertIn("- unverified: 2", text)
            self.assertEqual(totals["unverified"], 2)


if __name__ == "__main__":
    unittest.main()
