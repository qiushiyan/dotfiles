#!/usr/bin/env python3
"""scripts/exa's contract: what each command sends, what it prints, how it fails.

ISOLATION. urlopen is replaced, so no request leaves the process, and HOME is
a temporary directory, so the real ~/.secrets.shared is never read.
"""
import contextlib
import importlib.machinery
import importlib.util
import io
import json
import os
import pathlib
import sys
import tempfile
import unittest
import urllib.error
from unittest import mock

sys.dont_write_bytecode = True
SCRIPT = pathlib.Path(__file__).resolve().parent.parent / "scripts" / "exa"
loader = importlib.machinery.SourceFileLoader("exa_script", str(SCRIPT))
exa = importlib.util.module_from_spec(importlib.util.spec_from_loader("exa_script", loader))
loader.exec_module(exa)


class ExaTest(unittest.TestCase):
    def setUp(self):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.home = pathlib.Path(home.name)
        env = {"HOME": home.name, "PATH": os.environ["PATH"], "EXA_API_KEY": "from-env"}
        patch = mock.patch.dict(os.environ, env, clear=True)
        patch.start()
        self.addCleanup(patch.stop)
        self.sent = []

    def run_exa(self, reply, *argv):
        def urlopen(req, timeout):
            self.sent.append((req.full_url, json.loads(req.data), req.get_header("X-api-key")))
            if isinstance(reply, Exception):
                raise reply
            return io.BytesIO(json.dumps(reply).encode())
        out, err = io.StringIO(), io.StringIO()
        with mock.patch.object(exa.urllib.request, "urlopen", urlopen), \
                contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = exa.main(list(argv))
        return code, out.getvalue(), err.getvalue()

    def test_answer_numbers_its_sources(self):
        code, out, _ = self.run_exa({"answer": "One year [1].", "citations": [{"url": "https://a"}]}, "answer", "q")
        self.assertEqual((code, out), (0, "One year [1].\n\nSources:\n[1] https://a\n"))

    def test_search_sends_its_filters(self):
        self.run_exa({"results": []}, "search", "q", "--domain", "a.com", "--since", "2026-01-02", "-n", "3")
        body = self.sent[0][1]
        self.assertEqual((body["includeDomains"], body["startPublishedDate"], body["numResults"]),
                         (["a.com"], "2026-01-02", 3))

    def test_table_prints_each_rows_own_sources_once(self):
        cite = lambda field, url: {"field": field, "citations": [{"url": url}]}
        reply = {"output": {
            "content": {"rows": [{"name": "A", "forks": "yes"}, {"name": "B", "forks": "no"}]},
            "grounding": [cite("rows[0].name", "https://a"), cite("rows[0].forks", "https://a"),
                          cite("rows[1].forks", "https://b")]}}
        _, out, _ = self.run_exa(reply, "table", "q", "name", "forks")
        self.assertEqual(out, "## A\n- forks: yes\n- sources: https://a\n\n## B\n- forks: no\n- sources: https://b\n")

    def test_table_refuses_more_columns_than_exa_takes(self):
        code, _, err = self.run_exa({}, "table", "q", *"abcdefghij")
        self.assertEqual((code, self.sent), (1, []))
        self.assertIn("at most 9", err)

    def test_read_reports_the_page_it_could_not_read(self):
        reply = {"results": [], "statuses": [{"id": "https://r", "status": "error", "error": {"tag": "SOURCE_NOT_AVAILABLE"}}]}
        code, _, err = self.run_exa(reply, "read", "https://r")
        self.assertEqual(code, 1)
        self.assertIn("https://r: Exa cannot read this page (SOURCE_NOT_AVAILABLE)", err)

    def test_read_says_a_page_was_cut_before_its_text(self):
        reply = {"results": [{"title": "T", "url": "https://p", "text": "abcde"}]}
        _, out, _ = self.run_exa(reply, "read", "https://p", "--max-chars", "5")
        self.assertEqual(out, "# T\nhttps://p\n[only the first 5 characters; --max-chars gets more]\n\nabcde\n")

    def test_a_refusal_carries_exas_reason(self):
        refusal = urllib.error.HTTPError("u", 402, "", {}, io.BytesIO(b'{"error": "out of credits"}'))
        code, _, err = self.run_exa(refusal, "answer", "q")
        self.assertEqual((code, err), (1, "exa: Exa refused the request (HTTP 402): out of credits\n"))

    def test_key_falls_back_to_the_secrets_file(self):
        del os.environ["EXA_API_KEY"]
        (self.home / ".secrets.shared").write_text("export EXA_API_KEY=from-file\n")
        self.run_exa({"answer": "", "citations": []}, "answer", "q")
        self.assertEqual(self.sent[0][2], "from-file")

    def test_no_key_anywhere_sends_nothing(self):
        del os.environ["EXA_API_KEY"]
        code, _, err = self.run_exa({}, "answer", "q")
        self.assertEqual((code, self.sent), (1, []))
        self.assertIn("no EXA_API_KEY", err)


if __name__ == "__main__":
    unittest.main()
