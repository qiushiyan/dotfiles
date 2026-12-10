#!/usr/bin/env python3
# cout.zsh in a Rex block records commands for the installed cout, one recorder across nested and exec'd shells, a running command refused, copies through toclip.
# covers: zsh/.config/zsh/cout.zsh
"""cout.zsh's Rex wiring, with real Zsh in Rex blocks on a private Rex server.

The binary is $COUT_BIN, else the installed `cout` on PATH; its parsing,
indexing and limits are tested in ~/dev/cout, against a stand-in for Rex: no
suite reads a real server's data stream, so a Rex upgrade that changes it
shows first as a recording that breaks here. One
server per run, under a short temporary HOME (the server's socket lives there
and must fit a Unix socket path), so nothing reaches the live server; each
case gets a session and shell of its own. Every rex call runs with REX_SERVER,
REX_SESSION and REX_BLOCK removed, which would otherwise outrank HOME from
inside a Rex pane (docs/rex.md, § Where Rex's truth lives).
"""

import json
import os
import shutil
import subprocess
import tempfile
import time
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[5]
COUT = os.environ.get("COUT_BIN") or shutil.which("cout")
REX = shutil.which("rex")
MODULE = ROOT / "zsh/.config/zsh/cout.zsh"


@unittest.skipUnless(COUT and Path(COUT).is_file(), "cout binary not found; set COUT_BIN or install it")
@unittest.skipUnless(REX, "rex not on PATH")
class CoutRexTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        # Short, for the server socket under Library/Application Support/rex.
        cls.home = Path(tempfile.mkdtemp(prefix="cr.", dir="/tmp")).resolve()
        cls.addClassCleanup(shutil.rmtree, cls.home, True)
        cls.addClassCleanup(os.chdir, os.getcwd())
        os.chdir(cls.home)
        env = {k: v for k, v in os.environ.items()
               if not k.startswith("REX_") and k not in ("ZDOTDIR", "HISTFILE", "TERM_PROGRAM")}
        cls.env = dict(env, HOME=str(cls.home), ZDOTDIR=str(cls.home),
                       XDG_CACHE_HOME=str(cls.home / "cache"),
                       XDG_CONFIG_HOME=str(cls.home / ".config"))
        (cls.home / ".config/rex").mkdir(parents=True)
        bin_dir = cls.home / "bin"
        bin_dir.mkdir()
        clipboard = bin_dir / "pbcopy"
        clipboard.write_text('#!/bin/sh\ncat > "$HOME/clipboard"\n')
        clipboard.chmod(0o700)
        # Records where toclip was aimed from: in Rex, the block it runs in.
        toclip = bin_dir / "toclip"
        toclip.write_text('#!/bin/sh\nprintf "%s" "$REX_BLOCK" > "$HOME/toclip-from"\n'
                          'exec pbcopy\n')
        toclip.chmod(0o700)
        (bin_dir / "cout").symlink_to(Path(COUT).resolve())
        # Rex starts a block with the server's bare system PATH; the rc file
        # gives the shell the stubs, cout, and tmux (replay renders in it).
        tmux_dir = Path(shutil.which("tmux")).parent
        (cls.home / ".zshrc").write_text(
            f'export PATH={bin_dir}:{tmux_dir}:/usr/bin:/bin:/usr/sbin:/sbin\n'
            f'HISTFILE={cls.home}/.zsh_history\n'
            "PS1='%# '\n"
            f'source "{MODULE}"\n'
            '_cout_setup\n'
            '_test_tick() { print -rn -- $(( ++_test_n )) > "$HOME/generation"; }\n'
            'add-zsh-hook precmd _test_tick\n'
        )
        cls.server = subprocess.Popen([REX, "--autostart=false", "server", "run"], env=cls.env, cwd=cls.home,
                                      stdout=subprocess.DEVNULL, stderr=open(cls.home / "server.log", "w"))
        cls.addClassCleanup(cls.stop_server)
        deadline = time.monotonic() + 8
        while not cls.rex_ok("server", "status"):
            if time.monotonic() > deadline:
                raise RuntimeError("server did not start")
            time.sleep(.03)

    @classmethod
    def stop_server(cls):
        cls.rex_ok("server", "stop")
        try:
            cls.server.wait(timeout=5)
        except subprocess.TimeoutExpired:
            cls.server.kill()
            cls.server.wait()

    def setUp(self):
        for name in ("generation", "clipboard", "toclip-from"):
            (self.home / name).unlink(missing_ok=True)
        created = json.loads(self.rex("new", self._testMethodName[5:20], "--json", "--shell", "none",
                                      "-c", str(self.home), "--", "/bin/zsh", "-i"))
        self.block = created["initial_windows"][0]["block_ids"][0]
        self.wait(lambda: self.generation() == "1", "shell did not reach its first prompt")

    def tearDown(self):
        # The recorder deletes its store when its block closes; the next case
        # starts once it has.
        cache = self.home / "cache/cout"
        stores = list(cache.glob("pane-*")) if cache.exists() else []
        self.rex_ok("block", "close", self.block)
        deadline = time.monotonic() + 5
        while any(s.exists() for s in stores) and time.monotonic() < deadline:
            time.sleep(.03)

    def rex(self, *args):
        return subprocess.check_output([REX, "--autostart=false", *args], env=self.env, text=True,
                                       stderr=subprocess.PIPE)

    @classmethod
    def rex_ok(cls, *args):
        return subprocess.run([REX, "--autostart=false", *args], env=cls.env,
                              capture_output=True).returncode == 0

    def generation(self):
        try:
            return (self.home / "generation").read_text()
        except FileNotFoundError:
            return ""

    def wait(self, predicate, message="shell did not reach the expected state"):
        deadline = time.monotonic() + 8
        while time.monotonic() < deadline:
            if predicate():
                return
            time.sleep(.03)
        self.fail(message + ":\n" + self.screen())

    def screen(self):
        try:
            return self.rex("capture", "-b", self.block, "--unwrap", "--trim")
        except subprocess.CalledProcessError as e:
            return f"(no screen: {e.stderr})"

    def send(self, data):
        self.rex("send", "-b", self.block, data)

    def execute(self, command):
        generation = self.generation()
        self.send("\x1b[200~" + command + "\x1b[201~")
        self.send("\r")
        self.wait(lambda: self.generation() != generation)

    def store(self):
        """The block's store, refused unless it lies inside this test's cache."""
        cache = (self.home / "cache/cout").resolve()
        for manifest in cache.glob("pane-*/recorder.json"):
            if json.loads(manifest.read_text()).get("block") == self.block:
                store = manifest.parent.resolve()
                if cache in store.parents:
                    return store
        self.fail(f"no store for {self.block} inside {cache}")

    def state(self):
        return (self.store() / "state").read_text().split()

    def fenced(self, transcript, cwd=None):
        return f"\n```\n# run from {cwd or self.home}\n{transcript}```\n"

    def capture(self, success=True, index=1, env=None):
        result = subprocess.run([COUT, "--pane", self.block, "--print", str(index)],
                                env=env or self.env, text=True, capture_output=True)
        self.assertEqual(result.returncode == 0, success, result.stderr + result.stdout)
        return result.stdout if success else result.stderr

    def test_streams_exact_command_and_copies_from_the_block(self):
        cmd = "printf '\\033[31mhello\\033[0m\\n'; printf 'error\\n' >&2; false"
        self.execute(cmd)
        expected = self.fenced("$ " + cmd + "\nhello\nerror\n")
        self.assertEqual(self.capture(), expected)
        # cout in the block's own shell finds the block without --pane.
        self.execute("cout")
        self.assertEqual((self.home / "clipboard").read_text(), expected)
        self.assertEqual((self.home / "toclip-from").read_text(), self.block)
        self.assertEqual(self.capture(), expected)

    def test_nested_shell_and_exec_keep_one_recorder(self):
        self.execute("print parent")
        store = self.store()
        self.execute("zsh")
        self.execute("print child")
        self.assertEqual(self.capture(), self.fenced("$ print child\nchild\n"))
        self.execute("exit")
        self.assertEqual(self.capture(index=2), self.fenced("$ print parent\nparent\n"))
        self.execute("exec zsh")
        self.execute("print new")
        self.assertEqual(self.store(), store)
        self.assertEqual(self.capture(), self.fenced("$ print new\nnew\n"))

    def test_running_command_is_refused(self):
        self.execute("print hello")
        self.send("sleep 30\r")
        self.wait(lambda: self.state()[0] == "0")
        self.assertIn("no completed command", self.capture(success=False))
        self.send("\x03")
        self.wait(lambda: self.state()[0] == "1")
        self.assertEqual(self.capture(index=2), self.fenced("$ print hello\nhello\n"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
