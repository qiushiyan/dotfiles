#!/bin/zsh -f
# scripts/test.sh — the suites a change reaches, or every suite.
#
#   scripts/test.sh               the suites the changes since origin/main reach
#   scripts/test.sh -a            every suite
#   scripts/test.sh zsh rex       the suites whose path holds one of the words
#   scripts/test.sh -b HEAD       changes since HEAD only (uncommitted work)
#   scripts/test.sh -l [...]      list what would run, and why
#   scripts/test.sh -j 1 -t 60    one at a time, 60s per suite
#   make test [ALL=1] [T="zsh rex"]
#
# A suite is a tracked file named *.test.zsh, test-*.sh, test_*.py or
# test-*.py, or a mod's tests/*.test.ts(x), run with `claude plugin test`
# on its mod. Its header holds `# covers: <pattern>…` (`//` in a mod's), the
# repo paths whose change should run it (shell patterns, `*` crossing `/`);
# the suite's own file always does. A change to this script or the Makefile runs every suite.
#
# Each suite runs whole, in an empty directory of its own under a temporary
# one, never in this checkout (CLAUDE.md, red line 3), longest first by its
# last recorded time, killed with its process group past the time limit. One
# run at a time per machine: suites guard live state (clipboard, tmux and Rex
# servers), and two runs see each other's side effects, so a second run
# waits. A failed run's directory is kept for a day.

emulate -L zsh
setopt pipe_fail no_unset extended_glob
zmodload zsh/datetime zsh/system

REPO=${0:A:h:h}
TIMES=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-test/times

# --one ROOT N LIMIT SUITE: run one suite, leave its result in ROOT/N.{log,rc,s}.
if [[ ${1-} == --one ]]; then
  root=$2 n=$3 limit=$4 suite=$5
  case $suite in
    *.zsh)      run=(zsh $REPO/$suite) ;;
    *.sh)       run=(bash $REPO/$suite) ;;
    *.py)       run=(python3 $REPO/$suite) ;;
    *.ts|*.tsx) run=(claude plugin test $REPO/${suite%%/tests/*}) ;;
  esac
  mkdir -p $root/$n.cwd && cd -q $root/$n.cwd || exit 1
  t0=$EPOCHREALTIME
  # A new session with no controlling terminal, as an agent's tool shell
  # runs it: a suite that opens /dev/tty fails at once instead of stopping
  # on SIGTTIN or reading the person's keys. timeout leads that session's
  # process group and signals all of it, so a hung suite's servers and ptys
  # go with it.
  python3 -c 'import os, sys; os.setsid(); os.execvp(sys.argv[1], sys.argv[1:])' \
    timeout -k 10 $limit $run >$root/$n.log 2>&1 </dev/null
  rc=$?
  printf '%.1f' $(( EPOCHREALTIME - t0 )) >$root/$n.s
  print -r -- $rc >$root/$n.rc
  lines=("${(@f)$(<$root/$n.log)}")
  last=${lines[-1]-}
  case $rc in
    0)       word='ok  ' ;;
    124|137) word=TIME last="killed after ${limit}s; ${last}" ;;
    *)       word=FAIL ;;
  esac
  # One print, so lines from suites finishing together do not interleave.
  print -r -- "$word $(<$root/$n.s)s  $suite  | ${last[1,90]}"
  exit 0
fi

jobs=6 list=0 all=0 limit=300 base=''
while (( $# )); do
  case $1 in
    -a) all=1; shift ;;
    -b) base=${2:?-b takes a revision}; shift 2 ;;
    -j) jobs=${2:?-j takes a number}; shift 2 ;;
    -t) limit=${2:?-t takes seconds}; shift 2 ;;
    -l) list=1; shift ;;
    -h|--help) sed -n '2,/^$/{s/^# \{0,1\}//p;}' $0; exit 0 ;;
    -*) print -u2 "test.sh: unknown option $1 (see scripts/test.sh --help)"; exit 2 ;;
    *) break ;;
  esac
done

found=(${(f)"$(git -C $REPO ls-files | grep -E '(^|/)(test[-_][^/]*\.(sh|py)|[^/]*\.test\.zsh)$|^claude/\.claude/mods/[^/]+/tests/[^/]+\.test\.tsx?$')"})

# Each suite's covers patterns, from its header.
typeset -A covers
bare=()
for s in $found; do
  pats=(${=${(M)${(f)"$(head -40 $REPO/$s)"}:#(\#|//) covers: *}#(\#|//) covers: })
  (( $#pats )) || bare+=($s)
  covers[$s]=${(j: :)pats}
done
if (( $#bare )); then
  print -u2 "test.sh: these suites have no '# covers:' line in their header; add the paths whose change should run them:"
  print -u2 -l -- "  "$^bare
  exit 2
fi

# Which suites to run, and a reason for each.
typeset -A why
if (( $# )); then
  for s in $found; do
    for w in "$@"; do [[ $s == *$w* ]] && why[$s]="names $w" && break; done
  done
  (( $#why )) || { print -u2 "test.sh: no suite matches: $*"; exit 2 }
elif (( all )); then
  for s in $found; do why[$s]=all; done
else
  if [[ -z $base ]]; then
    base=$(git -C $REPO merge-base HEAD origin/main 2>/dev/null) || base=HEAD
  fi
  changed=(${(f)"$(git -C $REPO diff --name-only $base --; git -C $REPO ls-files --others --exclude-standard)"})
  if [[ -n ${(M)changed:#(scripts/test.sh|Makefile)} ]]; then
    for s in $found; do why[$s]="the runner changed"; done
  else
    uncovered=()
    for f in $changed; do
      hit=0
      for s in $found; do
        if [[ $f == $s ]]; then why[$s]=$f; hit=1; continue; fi
        for p in ${=covers[$s]}; do
          if [[ $f == ${~p} ]]; then (( ${+why[$s]} )) || why[$s]=$f; hit=1; break; fi
        done
      done
      (( hit )) || [[ $f == (docs/*|*.md) ]] || uncovered+=($f)
    done
    if (( $#uncovered )); then
      print -r -- "no suite covers: ${(j:, :)uncovered[1,8]}${${(M)$#uncovered:#<9->}:+ and $(( $#uncovered - 8 )) more}"
    fi
    if (( ! $#why )); then
      print -r -- "no suite covers the ${#changed} changed files since ${base[1,8]}; make test ALL=1 runs every suite"
      exit 0
    fi
  fi
fi

# Longest first by the last recorded time, a suite with none first of all.
typeset -A last
[[ -r $TIMES ]] && while read -r secs s; do last[$s]=$secs; done <$TIMES
suites=()
for s in ${(k)why}; do suites+=("${last[$s]-9999} $s"); done
suites=(${${(On)suites}#* })

if (( list )); then
  for s in $suites; do print -r -- "$s  (${why[$s]})"; done
  exit 0
fi

# One lock per user whatever TMPDIR a session sets.
lock=$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null)
lock=${${lock:-/tmp/}%/}/dotfiles-test.lock
: >>$lock || { print -u2 "test.sh: cannot write $lock"; exit 2 }
# Who holds it goes in a file beside it: closing any descriptor on the
# lock file itself would drop this process's lock.
if ! zsystem flock -t 0 $lock 2>/dev/null; then
  print -r -- "waiting for the other test run on this machine (${$(cat $lock.who 2>/dev/null):-holder unknown})"
  zsystem flock $lock || { print -u2 "test.sh: cannot lock $lock"; exit 2 }
fi
print -r -- "pid $$ in ${PWD/#$HOME/~} since $(strftime %H:%M:%S $EPOCHSECONDS)" >$lock.who

tmp=${TMPDIR:-/tmp}; tmp=${tmp%/}
for d in $tmp/dotfiles-test.*(N/mh+24); do rm -rf -- $d; done
root=$(mktemp -d $tmp/dotfiles-test.XXXXXX) || exit 1
t0=$EPOCHREALTIME
n=0
for s in $suites; do print -r -- "$root $(( ++n )) $limit $s"; done |
  xargs -P $jobs -L 1 $0 --one

failed=()
typeset -A now
for (( i = 1; i <= $#suites; i++ )); do
  [[ -r $root/$i.s ]] && now[$suites[i]]=$(<$root/$i.s)
  [[ $(<$root/$i.rc) == 0 ]] 2>/dev/null || failed+=("$suites[i]  $root/$i.log")
done
for s in ${(k)now}; do last[$s]=$now[$s]; done
mkdir -p ${TIMES:h} && for s in ${(k)last}; do print -r -- "$last[$s] $s"; done >$TIMES
printf '%d suites, %d failed, %.0fs\n' $#suites $#failed $(( EPOCHREALTIME - t0 ))
if (( $#failed )); then
  print -r -- "failed (output kept):"
  print -rl -- "  "$^failed
  exit 1
fi
rm -rf -- $root
exit 0
