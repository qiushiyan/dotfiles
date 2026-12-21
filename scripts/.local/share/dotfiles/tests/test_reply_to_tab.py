#!/usr/bin/env python3
# reply-to-tab types into a live tab only when its box is free, and reports arrival only from the prompt itself.
# covers: claude/.claude/skills/start-session/scripts/reply-to-tab rex/.local/bin/rex-submit
"""Stand-ins for drive and rex answer from a JSON state file and log every key sent."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[5] / "claude/.claude/skills/start-session/scripts/reply-to-tab"

STAND_IN = '''#!/usr/bin/env python3
import json, os, pathlib, sys
at = pathlib.Path(os.environ["REPLY_STATE"]); s = json.loads(at.read_text()); a = sys.argv[1:]
if sys.argv[0].endswith("drive"):
    s["drive"]["text"] = s["prompt"] if "--user" in a else "a reply"
    print(json.dumps(s["drive"]))
elif a[0] == "ls":
    print(json.dumps({"sessions": [{"session_id": "session:1"}]}))
elif a[0] == "block":
    print(json.dumps({"blocks": [{"block_id": "block:00abc123"}]}))
elif a[0] == "capture":
    print("box\\n-- INSERT --" if s["insert"] else "box\\nstatus")
elif a[0] == "send":
    s["sent"].append(a[-1])
    if a[-1] == "i":
        s["insert"] = True
    elif s["submits"]:
        s["prompt"] = '<pasted id="1">\\n' + a[-1] + "\\n</pasted>"
    else:
        s["drive"].update(input="typed", input_text=a[-1])
    at.write_text(json.dumps(s))
'''


class ReplyToTab(unittest.TestCase):
    def reply(self, *flags, insert=True, submits=True, **drive):
        with tempfile.TemporaryDirectory() as d:
            for name in ("drive", "rex"):
                (Path(d) / name).write_text(STAND_IN)
                (Path(d) / name).chmod(0o755)
            (Path(d) / "rex-submit").symlink_to(SCRIPT.parents[5] / "rex/.local/bin/rex-submit")
            state, message = Path(d) / "state.json", Path(d) / "reply.md"
            message.write_text("Go ahead.\nBuild it.\n")
            state.write_text(json.dumps({"insert": insert, "submits": submits, "sent": [], "prompt": "before", "drive": {
                "session": "abc123", "state": "done", "view": "abc123@1", "input": "empty", **drive}}))
            # The script sleeps between keys and reads; the stand-ins need none of it.
            (Path(d) / "sitecustomize.py").write_text("import time\ntime.sleep = lambda s: None\n")
            result = subprocess.run([SCRIPT, *flags, "abc123", "abc123@1", message], capture_output=True, text=True, cwd=d,
                env={**os.environ, "PATH": f"{d}:{os.environ['PATH']}", "PYTHONPATH": d, "REPLY_STATE": str(state)})
            return result.returncode, json.loads(state.read_text())["sent"], result.stderr

    def test_arrives_from_either_vim_mode(self):
        self.assertEqual(self.reply()[:2], (0, ["Go ahead.\nBuild it."]))
        self.assertEqual(self.reply(insert=False)[:2], (0, ["i", "Go ahead.\nBuild it."]))

    def test_types_nothing_into_a_tab_that_is_not_free(self):
        for why in ({"input": "typed", "input_text": "my draft"}, {"input": "unknown"}, {"input": "prompt"},
                    {"view": "abc123@2"}, {"state": "working"}, {"driven_by": "a in batch b"}):
            with self.subTest(why):
                self.assertEqual(self.reply(**why)[:2], (1, []))

    def test_driven_passes_only_the_driver(self):
        self.assertEqual(self.reply("--driven", driven_by="a in batch b")[0], 0)
        self.assertEqual(self.reply("--driven", driven_by="a in batch b", input="unknown")[:2], (1, []))

    def test_text_left_in_the_box_is_not_an_arrival(self):
        code, _, said = self.reply(submits=False)
        self.assertEqual(code, 3)
        self.assertIn("still holds the text", said)


if __name__ == "__main__":
    unittest.main()
