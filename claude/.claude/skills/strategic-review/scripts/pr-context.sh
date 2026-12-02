#!/usr/bin/env bash
# pr-context.sh: the opening read of a strategic review in one call.
#
# Prints a digest: what the PR is, where its code is, how CI stands at its
# head, who commented, and what it changed. Writes the context file
# <out-dir>/pr-<N>.md (the description, every commit message, every file,
# inline review threads, top-level PR comments, and capped tails of failing
# CI logs) for later reads and for the area subagents' briefs.
#
# usage: pr-context.sh <pr number or URL> [out-dir]
#
# Run it from a checkout of the PR's repository: it then fetches the head,
# computes the merge-base, takes the file list from git and finds a worktree
# already on the branch. Elsewhere it falls back to the GitHub API.
#
# It replaces `gh pr view --json` for two reasons: keys come out in
# alphabetical order, so `| head -c` cuts files, title and url off behind the
# commits; and `files` stops at 100 entries without saying so.
set -uo pipefail

pr=${1:?usage: pr-context.sh <pr number or URL> [out-dir]}
out_dir=${2:-$(mktemp -d)}
mkdir -p "$out_dir" || exit 1

max_ci_logs=${PR_CONTEXT_MAX_CI_LOGS:-10}
ci_log_lines=${PR_CONTEXT_CI_LOG_LINES:-80}
ci_log_bytes=${PR_CONTEXT_CI_LOG_BYTES:-8192}
max_thread_chars=${PR_CONTEXT_MAX_THREAD_COMMENT_CHARS:-8000}
max_comment_chars=${PR_CONTEXT_MAX_COMMENT_CHARS:-4000}

tmp_dir=$(mktemp -d)
cleanup() { rm -rf "$tmp_dir"; }
trap cleanup EXIT

fields=number,title,url,state,isDraft,mergeable,author,labels,headRefName,headRefOid,baseRefName,additions,deletions,body,commits,comments
if ! meta=$(gh pr view "$pr" --json "$fields"); then
  echo "pr-context.sh: gh could not read PR $pr (its error is above). A bare number resolves against this directory's repository; pass the PR's URL to read one elsewhere." >&2
  exit 1
fi
j() { jq -r "$1" <<<"$meta"; }

n=$(j .number)
url=$(j .url)
repo=$(j '.url | capture("github.com/(?<r>[^/]+/[^/]+)/pull").r')
owner=${repo%%/*}
rname=${repo#*/}
branch=$(j .headRefName)
head=$(j .headRefOid)
base=$(j .baseRefName)
file="$out_dir/pr-$n.md"

# Local git, when this checkout's origin is the PR's repository.
mb='' numstat='' worktree_line=''
origin_url=$(git remote get-url origin 2>/dev/null || true)
if [[ $origin_url == *"$repo"* ]]; then
  git fetch -q origin "pull/$n/head" "$base" 2>/dev/null || true
  if git cat-file -e "$head^{commit}" 2>/dev/null; then
    mb=$(git merge-base "origin/$base" "$head" 2>/dev/null || true)
  fi
  if [[ -n $mb ]]; then
    numstat=$(git diff --numstat "$mb" "$head")
    diff_line="diff: git diff ${mb:0:11} ${head:0:11}  (merge-base with origin/$base, then the head; both commits are local)"
  else
    diff_line="diff: no merge-base: fetching the head or origin/$base failed in this checkout; the files below come from the GitHub API"
  fi
  wt=$(git worktree list --porcelain | awk -v b="refs/heads/$branch" '
    /^worktree / { path = substr($0, 10) }
    /^HEAD /     { at = $2 }
    $0 == "branch " b { print path "\t" at; exit }')
  if [[ -n $wt ]]; then
    wt_path=${wt%%$'\t'*}
    wt_at=${wt##*$'\t'}
    dirty=$(git -C "$wt_path" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
    state=$([[ $wt_at == "$head" ]] && echo "at head" || echo "at ${wt_at:0:11}, head is ${head:0:11}")
    [[ $dirty != 0 ]] && state="$state, $dirty uncommitted"
    worktree_line="worktree on $branch: $wt_path ($state)"
  else
    worktree_line="worktree on $branch: none in this checkout"
  fi
else
  diff_line="diff: no merge-base: not run from a checkout of $repo; the files below come from the GitHub API"
fi
if [[ -z $mb ]]; then
  numstat=$(gh api "repos/$repo/pulls/$n/files" --paginate \
    --jq '.[] | "\(.additions)\t\(.deletions)\t\(.filename)"' 2>/dev/null || true)
fi

# CI at the head, failures and pending runs named. gh exits non-zero for
# failing or pending checks, so only an empty output means the read failed.
checks_err="$tmp_dir/checks.err"
checks=$(gh pr checks "$n" --repo "$repo" --json name,bucket,link 2>"$checks_err" || true)
fail_checks='[]'
nfail=0
if [[ -z $checks || $checks == "[]" ]]; then
  ci="CI: $(head -1 "$checks_err")"
  [[ $ci == "CI: " ]] && ci="CI: no checks reported"
else
  ci=$(jq -r '
    (group_by(.bucket) | map("\(length) \(.[0].bucket)") | join(", ")) as $counts
    | "CI at head: \($counts)",
      (.[] | select(.bucket != "pass" and .bucket != "skipping")
           | "  \(.bucket | ascii_upcase)  \(.name)  \(.link)")' <<<"$checks")
  fail_checks=$(jq -c '[.[] | select(.bucket == "fail")]' <<<"$checks")
  nfail=$(jq 'length' <<<"$fail_checks")
  if (( nfail > 0 )); then
    ci="$ci"$'\n'"  Failing CI log tails: in the context file"
  fi
fi

# Capped tails of failing CI logs, written into the context file only.
ci_logs_file="$tmp_dir/ci-logs.md"
if (( nfail > 0 )); then
  {
    echo "## Failing CI logs ($nfail failing $( (( nfail == 1 )) && echo check || echo checks ))"
    seen_targets=""
    fetched=0
    for (( i = 0; i < nfail; i++ )); do
      if (( fetched >= max_ci_logs )); then
        echo
        echo "_... $((nfail - fetched)) more failing checks not fetched (cap: $max_ci_logs)._"
        break
      fi
      cname=$(jq -r --argjson i "$i" '.[$i].name' <<<"$fail_checks")
      clink=$(jq -r --argjson i "$i" '.[$i].link // ""' <<<"$fail_checks")
      echo
      echo "### $cname"
      [[ -n $clink ]] && echo "$clink"
      target='' mode='' tid=''
      if [[ $clink =~ /actions/runs/([0-9]+)/job/([0-9]+) ]]; then
        tid=${BASH_REMATCH[2]}
        target="job:$tid"
        mode="job"
      elif [[ $clink =~ /actions/runs/([0-9]+) ]]; then
        tid=${BASH_REMATCH[1]}
        target="run:$tid"
        mode="run"
      fi
      if [[ -z $target ]]; then
        echo
        echo "_(not a GitHub Actions job; see link above)_"
        continue
      fi
      if grep -Fqx "$target" <<<"$seen_targets"; then
        echo
        echo "_(same Actions log already included above)_"
        continue
      fi
      seen_targets="${seen_targets}${target}"$'\n'
      fetched=$((fetched + 1))
      log_out="$tmp_dir/ci-$i.out"
      log_err="$tmp_dir/ci-$i.err"
      if [[ $mode == "job" ]]; then
        gh run view --job "$tid" --repo "$repo" --log-failed >"$log_out" 2>"$log_err"
        rc=$?
      else
        gh run view "$tid" --repo "$repo" --log-failed >"$log_out" 2>"$log_err"
        rc=$?
      fi
      if (( rc != 0 )); then
        err1=$(head -1 "$log_err")
        echo
        echo "_(failed to read log${err1:+: $err1})_"
      elif [[ ! -s $log_out ]]; then
        echo
        echo "_(no failed-step log returned)_"
      else
        perl -e '
          my ($max_lines, $max_bytes, $path) = @ARGV;
          open my $fh, "<:raw", $path or exit 1;
          binmode STDOUT, ":raw";
          local $/;
          my $raw = <$fh>;
          close $fh;
          $raw =~ s/\xef\xbb\xbf//g;
          $raw =~ s/(?:\e|\^\[)\[[0-9;?]*[ -\/]*[@-~]//g;
          $raw =~ s/\r//g;
          $raw =~ s/\n\z//;
          my @lines = split /\n/, $raw, -1;
          my $total = scalar @lines;
          my $cut = 0;
          if ($total > $max_lines) {
            @lines = @lines[$total - $max_lines .. $total - 1];
            $cut = 1;
          }
          my @kept;
          my $bytes = 0;
          for (my $i = $#lines; $i >= 0; $i--) {
            my $l = $lines[$i];
            my $len = length($l) + 1;
            if ($bytes + $len > $max_bytes) {
              if (!@kept) {
                my $tail = substr($l, -$max_bytes);
                unshift @kept, $tail;
                $bytes = length($tail);
              }
              $cut = 1;
              last;
            }
            unshift @kept, $l;
            $bytes += $len;
          }
          my $shown = scalar @kept;
          if ($cut) {
            print "\n_(showing last $shown of $total lines; cap: $max_lines lines / $max_bytes bytes)_\n";
          }
          print "\n~~~~text\n", join("\n", @kept), "\n~~~~\n";
        ' "$ci_log_lines" "$ci_log_bytes" "$log_out"
      fi
    done
  } >"$ci_logs_file"
fi

# Inline review threads (with resolved state and bodies) via GraphQL, so the
# rounds that patched the same place and open bot threads are in one read.
# Keep reviewThreads.pageInfo as the sole pageInfo so gh --paginate tracks it.
threads_query='query($owner: String!, $name: String!, $number: Int!, $endCursor: String) {
  repository(owner: $owner, name: $name) {
    pullRequest(number: $number) {
      reviewThreads(first: 100, after: $endCursor) {
        pageInfo { hasNextPage endCursor }
        nodes {
          isResolved
          isOutdated
          path
          line
          originalLine
          comments(first: 100) {
            totalCount
            nodes {
              author { login }
              createdAt
              body
            }
          }
        }
      }
    }
  }
}'
threads_raw="$tmp_dir/threads-raw.json"
threads_json_file="$tmp_dir/threads.json"
threads_ok=0
if gh api graphql --paginate -F owner="$owner" -F name="$rname" -F number="$n" -f query="$threads_query" >"$threads_raw" 2>/dev/null; then
  if jq -s 'if length > 0 and all(.[]; .data.repository.pullRequest.reviewThreads != null) then [.[].data.repository.pullRequest.reviewThreads.nodes[]] else error("missing reviewThreads") end' "$threads_raw" >"$threads_json_file" 2>/dev/null; then
    threads_ok=1
  fi
fi

if (( threads_ok )); then
  nthreads=$(jq 'length' "$threads_json_file")
  nunresolved=$(jq '[.[] | select(.isResolved | not)] | length' "$threads_json_file")
  inline=$(jq -r '
    [.[] | .comments.nodes[] | (.author.login // "ghost")]
    | group_by(.) | map({k: .[0], n: length}) | sort_by(-.n, .k)
    | map("\(.k) \(.n)") | join(", ")' "$threads_json_file")
  if [[ -n $inline ]]; then
    inline="inline by $inline ($nunresolved unresolved of $nthreads $( (( nthreads == 1 )) && echo thread || echo threads ))"
  else
    inline="none inline"
  fi
else
  inline="inline comments could not be read"
fi
npr_comments=$(j '.comments | length')
comments="Comments: $inline; $npr_comments on the PR"

case $(j 'if .state == "OPEN" then .mergeable else "" end') in
  MERGEABLE) merge="merges cleanly into $base" ;;
  CONFLICTING) merge="conflicts with $base" ;;
  *) merge='' ;;
esac
status="$(j .state) · $(j 'if .isDraft then "draft" else "not draft" end')${merge:+ · $merge} · by $(j .author.login) · labels: $(j '[.labels[].name] | join(", ") | if . == "" then "none" else . end')"

specs=$(awk -F'\t' '$3 ~ /(^|\/)specs?\/.*\.md$/ { printf "  %s (+%s -%s)\n", $3, $1, $2 }' <<<"$numstat")
body=$(j .body | perl -0pe 's/<!--.*?-->//gs')
[[ -z ${body//[[:space:]]/} ]] && body="(no description)"
nfiles=$(grep -c . <<<"$numstat" || true)

# Commits from git when it has them: GitHub cuts a subject near 70
# characters. Merges of the base carry no review history and are counted only.
if [[ -n $mb ]]; then
  subjects=$(git log --reverse --no-merges --format='%h %s' "$mb..$head")
  messages=$(git log --reverse --no-merges --format='%n### %h %s%n%n%b' "$mb..$head")
  merges=$(git rev-list --count --merges "$mb..$head")
else
  subjects=$(j '.commits[] | "\(.oid[0:11]) \(.messageHeadline)"')
  messages=$(j '.commits[] | "\n### \(.oid[0:11]) \(.messageHeadline)\n\n\(.messageBody)"')
  merges=0
fi
messages=$(grep -v -E '^(Co-Authored-By|Signed-off-by):' <<<"$messages")
ncommits=$(grep -c . <<<"$subjects" || true)
merge_note=$( (( merges > 0 )) && echo ", $merges merges not listed" )

files_table() {
  sort -t$'\t' -k3 <<<"$numstat" | awk -F'\t' '{ printf "%+6s %-6s %s\n", "+" $1, "-" $2, $3 }'
}

render_threads() {
  if (( ! threads_ok )); then
    echo "## Review threads"
    echo
    echo "_(review threads could not be read)_"
    return
  fi
  perl -Mutf8 -MJSON::PP -MEncode -e '
    binmode STDOUT, ":utf8";
    my ($path, $cap) = @ARGV;
    open my $fh, "<:raw", $path or exit 1;
    local $/;
    my $threads = JSON::PP::decode_json(<$fh>);
    close $fh;
    my $total = scalar @$threads;
    my $unresolved = scalar grep { !$_->{isResolved} } @$threads;
    print "## Review threads ($total total, $unresolved unresolved)\n";
    if ($total == 0) {
      print "\n(none)\n";
      exit 0;
    }
    my $idx = 0;
    for my $t (@$threads) {
      $idx++;
      my $file = $t->{path} // "(unknown file)";
      my $line = defined $t->{line} ? $t->{line} : $t->{originalLine};
      my $loc = defined $line ? "$file:$line" : $file;
      my @tags = ($t->{isResolved} ? "resolved" : "unresolved");
      push @tags, "outdated" if $t->{isOutdated};
      print "\n### Thread $idx · `$loc` · ", join(", ", @tags), "\n";
      my $nodes = ($t->{comments} && $t->{comments}{nodes}) ? $t->{comments}{nodes} : [];
      for my $c (@$nodes) {
        my $author = ($c->{author} && defined $c->{author}{login}) ? $c->{author}{login} : "ghost";
        my $at = $c->{createdAt} // "";
        my $body = $c->{body} // "";
        $body =~ s/\r//g;
        $body =~ s/<!--.*?-->//gs;
        $body =~ s/\n{3,}/\n\n/g;
        $body =~ s/^\s+|\s+$//g;
        my $orig_len = length($body);
        if ($cap > 0 && $orig_len > $cap) {
          $body = substr($body, 0, $cap) . "\n\n... (truncated; $orig_len chars total)";
        }
        $body = "(empty)" if $body eq "";
        print "\n**\@$author** ($at):\n\n$body\n";
      }
      my $total_in_thread = ($t->{comments} && defined $t->{comments}{totalCount}) ? $t->{comments}{totalCount} : scalar(@$nodes);
      if ($total_in_thread > scalar(@$nodes)) {
        print "\n_(", ($total_in_thread - scalar(@$nodes)), " more comments in thread omitted)_\n";
      }
    }
  ' "$threads_json_file" "$max_thread_chars"
}

render_pr_comments() {
  local meta_file="$tmp_dir/meta.json"
  printf '%s' "$meta" >"$meta_file"
  perl -Mutf8 -MJSON::PP -MEncode -e '
    binmode STDOUT, ":utf8";
    my ($path, $cap) = @ARGV;
    open my $fh, "<:raw", $path or exit 1;
    local $/;
    my $meta = JSON::PP::decode_json(<$fh>);
    close $fh;
    my $comments = $meta->{comments} || [];
    my $total = scalar @$comments;
    print "## PR comments ($total)\n";
    if ($total == 0) {
      print "\n(none)\n";
      exit 0;
    }
    my $idx = 0;
    for my $c (@$comments) {
      $idx++;
      my $author = ($c->{author} && defined $c->{author}{login}) ? $c->{author}{login} : "ghost";
      my $at = $c->{createdAt} // "";
      print "\n### Comment $idx · **\@$author** ($at)\n";
      if ($c->{isMinimized}) {
        my $reason = $c->{minimizedReason} // "";
        print "\n_(minimized", ($reason ne "" ? ": $reason" : ""), ")_\n";
        next;
      }
      my $body = $c->{body} // "";
      $body =~ s/\r//g;
      $body =~ s/<!--.*?-->//gs;
      $body =~ s/\n{3,}/\n\n/g;
      $body =~ s/^\s+|\s+$//g;
      my $orig_len = length($body);
      if ($cap > 0 && $orig_len > $cap) {
        $body = substr($body, 0, $cap) . "\n\n... (truncated; $orig_len chars total)";
      }
      $body = "(empty)" if $body eq "";
      print "\n$body\n";
    }
  ' "$meta_file" "$max_comment_chars"
}

# The context file.
{
  echo "# PR #$n: $(j .title)"
  echo
  echo "$url"
  echo "head $branch @ $head; base $base${mb:+, merge-base $mb}"
  echo
  echo "## Description"
  echo
  echo "$body"
  echo
  echo "## Commits ($ncommits, oldest first$merge_note)"
  echo "$messages"
  echo
  echo "## Files ($nfiles)"
  echo
  files_table
  echo
  render_threads
  echo
  render_pr_comments
  if (( nfail > 0 )) && [[ -s $ci_logs_file ]]; then
    echo
    cat "$ci_logs_file"
  fi
} >"$file"

# The digest.
echo "PR #$n  $(j .title)"
echo "$url"
echo "$status"
echo "head $branch @ ${head:0:11} · base $base"
echo "$diff_line"
[[ -n $worktree_line ]] && echo "$worktree_line"
echo "+$(j .additions) -$(j .deletions) · $nfiles files · $ncommits commits"
echo
echo "$ci"
echo "$comments"
if [[ -n $specs ]]; then
  echo "Specs in the diff:"
  echo "$specs"
fi
echo
ci_ctx_note=$( (( nfail > 0 )) && echo ", failing CI logs" || true )
echo "Context file (description, commits, files, review threads, PR comments${ci_ctx_note}): $file"
echo
echo "## Description"
echo
echo "$body"
echo
echo "## Commits ($ncommits, oldest first$merge_note; messages in the context file)"
echo "$subjects"
echo
if (( nfiles <= 120 )); then
  echo "## Files ($nfiles)"
  files_table
else
  echo "## Files ($nfiles, by directory; every file in the context file)"
  awk -F'\t' '{
      n = split($3, p, "/"); d = p[1]; for (i = 2; i < n && i <= 3; i++) d = d "/" p[i]
      a[d] += $1; r[d] += $2; c[d]++
    } END { for (d in c) printf "%s\t+%d -%d, %d file%s\n", d, a[d], r[d], c[d], (c[d] > 1 ? "s" : "") }' <<<"$numstat" \
    | sort | column -t -s$'\t'
fi
