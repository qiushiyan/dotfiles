#!/bin/zsh -l
# Open a page, click its button and see it change. Another machine: ssh mac 'zsh -ls' < probe-browser.sh
probe_session="upgrade-$$"
probe_browser() { agent-browser --session "$probe_session" "$@" </dev/null; }
trap 'probe_browser close >/dev/null 2>&1' EXIT
type -a agent-browser
if (( $(agent-browser skills get core </dev/null | wc -w) < 500 )); then echo "FAIL: the CLI serves no core guide"; exit 1; fi
probe_browser open 'data:text/html,<button onclick="this.textContent=&quot;Done&quot;">Go</button>'
probe_browser snapshot -i
probe_browser click @e1
probe_browser wait --text Done
if probe_browser snapshot -i | grep '"Done"'; then echo "ok: $(agent-browser --version)"; else echo "FAIL: the click changed nothing"; exit 1; fi
