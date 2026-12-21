#!/usr/bin/env python3
# A prompt sent to a Claude Code pane stands whole in its box; any other pane gets Rex's own paste.
# covers: rex/.local/bin/rex rex/.local/bin/rex-submit
"""A stand-in Rex CLI, found through REX_BIN_DIR as in a pane, logs what the wrapper runs."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

BIN = Path(__file__).resolve().parents[5] / "rex/.local/bin"
REX = '''#!/usr/bin/env python3
import json, os, sys
a = sys.argv[1:]
if "program_status" in a:
    print(json.dumps({"records": [{"id": os.environ["APP"], "app": os.environ["APP"]}]}))
else:
    print(json.dumps({"args": a, "stdin": sys.stdin.read()}))
'''


class RexSubmit(unittest.TestCase):
    def sent(self, *args, app="claude", stdin=""):
        with tempfile.TemporaryDirectory() as d:
            (Path(d) / "rex").write_text(REX)
            (Path(d) / "rex").chmod(0o755)
            env = {k: v for k, v in os.environ.items() if not k.startswith("REX_")}
            result = subprocess.run([BIN / "rex", *args], input=stdin, capture_output=True, text=True, cwd=d, timeout=20,
                                    env={**env, "HOME": d, "APP": app, "REX_BIN_DIR": d, "PATH": f"{BIN}:{os.environ['PATH']}"})
            self.assertEqual(result.returncode, 0, result.stderr)
            return json.loads(result.stdout)

    def box(self, text, **how):
        """The input box after the keys, checking that no paste is one Claude Code folds or turns into an image."""
        keys = self.sent("send", "--submit", "-b", "b1", text, **how)["args"][-1]
        self.assertEqual((keys[-1], keys.count("\r")), ("\r", 1))
        for paste in re.findall("\x1b\\[200~(.*?)\x1b\\[201~", keys, re.S):
            self.assertLessEqual(len(paste), 800)
            self.assertNotIn("\n", paste)
            self.assertNotRegex(paste, r"\.png\b")
        return re.sub("\x1b\\[20[01]~", "", keys[:-1])

    def test_a_long_prompt_arrives_unfolded_and_whole(self):
        text = "/drive-session " + "do the next part 中文 🙂. " * 90 + "\n\n- one\n\t- two `x` $HOME\n/tmp/a.png\nend"
        self.assertEqual(self.box(text), text)

    def test_a_mention_at_a_line_end_is_closed(self):
        self.assertEqual(self.box("read @/a/b.md\nand @c.md"), "read @/a/b.md \nand @c.md ")

    def test_text_cannot_end_its_own_paste(self):
        self.assertEqual(self.box("a\x1b[201~\rb"), "a[201~\nb")

    def test_stdin_and_the_target_pass_through(self):
        args = self.sent("send", "-s", "s1", "--submit", "-b", "b1", stdin="hi\n")["args"]
        self.assertEqual(args, ["send", "--block", "b1", "--session", "s1", "--", "\x1b[200~hi\x1b[201~\r"])

    def test_every_way_to_write_the_command_is_covered(self):
        typed = "\x1b[200~hi\x1b[201~\r"
        self.assertEqual(self.sent("block", "send", "-b", "b1", "--submit", "hi")["args"], ["send", "--block", "b1", "--", typed])
        self.assertEqual(self.sent("-S", "mac", "--autostart=false", "send", "-b", "b1", "hi", "--submit")["args"],
                         ["-S", "mac", "--autostart=false", "send", "--block", "b1", "--", typed])
        other = ["run", "--", "mail", "send", "--submit", "hi"]
        self.assertEqual(self.sent(*other)["args"], other)

    def test_other_panes_and_options_get_rex_itself(self):
        self.assertEqual(self.sent("send", "--submit", "-b", "b1", "make\nx", app="shell")["args"],
                         ["send", "--submit", "-b", "b1", "make\nx"])
        self.assertEqual(self.sent("send", "--submit", "-b", "b1", app="shell", stdin="make\n")["stdin"], "make\n")
        self.assertEqual(self.sent("send", "--submit", "--verbose", "hi")["args"], ["send", "--submit", "--verbose", "hi"])


if __name__ == "__main__":
    unittest.main()
