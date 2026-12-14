# The main app

A merge does not release the app. Release it with `pl-deploy-main-app-prod`
unless a release already running or started since
the merge carries this merge commit; one built from an earlier develop does
not. That release also promotes the Loopy master when one is owed. Rerun the
check to confirm it serves.

## Which regions

The app and the Loopy master run in two regions, EU and US, each released on
its own. The release skills ask which region first. When the user has named
one for this change, that is the answer; otherwise this is their standing
one, and the check applies its date:

- **Before 4 January 2027:** both. EU through its smoke test, then US on the
  same commit.
- **From 4 January 2027:** EU. US waits for the user's word, because Burns &
  McDonnell's people start on the US stack that week and a release under an
  open tab can break it until they reload. The report gives the check's US
  line, with how far behind EU it is.

When the user releases the held US, it goes out 09:00 to 12:00 UK time,
before the US working day, on the commit EU already serves, so one release
carries everything held.

A fix for a problem a US customer reported is the exception to waiting
quietly: ask for its US release at once, with the reason. Until US serves a
change, a US reporter is not told it shipped, and a read owed on US stays
open.

A migration gate the release flags: read what it flags. One that drops or
rewrites customer data, installs something that writes it, or that the
release skill calls breaking (one the serving release cannot run against)
stops the closeout. Any other you override: the user's standing instruction
(`~/dotfiles/docs/session-pipeline.md` § Who decides) is the person's word
the release skill asks for. Set it with the acknowledgement the gate
suggests, its reason quoting that rule, and say so in the report.

A fix someone reported through a support ticket owes them a reply: draft it
with `pl-taodesk-tickets` and leave it for the user's word, and link the ticket
(`https://support.planlab.ai/staff/t/<REF>`) in any Slack post about the fix.
