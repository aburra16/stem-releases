#!/usr/bin/env bash
# Connects an assistant on this machine to one Tapestry brain.
#
#   bash connect-assistant.sh https://<name>.tapestry.ninja
#
# It gets the `tapestry` command, makes a key for the assistant (never yours), asks you to add that
# key as an admin of the brain, checks the connection, and leaves a folder to open in Claude Code.
# Everything it makes is in that one folder (default ~/tapestry-assistant), apart from the `tapestry`
# command that npm puts on your PATH and, where the method page isn't beside this script, a `node_modules`
# in this repo for writing it. The code and the key sit inside the folder, in `.tapestry`.
# It is safe to run again: it keeps the key and the folder.
set -euo pipefail

REPO_URL="https://github.com/TapestryProtocol/tapestry.git"
COMMIT="030d8819a4a773b9ffd0a69b20b1824510f3d369"
# The Stem release whose guidance the assistant reads. It has to be the release the brain has loaded.
STEM_RELEASE="1.2.0"
PROFILE="claude"
BASE="${TAPESTRY_ASSISTANT_DIR:-$HOME/tapestry-assistant}"
CONNECTOR="none"
WAIT=1
BRAIN=""

say()  { printf '%s\n' "$*"; }
step() { printf '\n== %s\n' "$*"; }
die()  { printf '\nStopped: %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
bash connect-assistant.sh <brain address> [options]

  <brain address>      for example https://<name>.tapestry.ninja
  --dir <folder>       the folder to make, and to open in Claude Code
                       (default ~/tapestry-assistant)
  --connector read     also set up the connector for the folder, reading only
  --connector write    the same, and it may add and change entries
  --commit <id>        the commit of the Tapestry code to use (40 characters)
  --no-wait            don't pause for the admin step (for a second run)
  -h, --help           this text
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dir)       [ $# -ge 2 ] || die "--dir needs a folder"; BASE="$2"; shift 2 ;;
    --connector) [ $# -ge 2 ] || die "--connector needs read or write"; CONNECTOR="$2"; shift 2 ;;
    --commit)    [ $# -ge 2 ] || die "--commit needs an id"; COMMIT="$2"; shift 2 ;;
    --no-wait)   WAIT=0; shift ;;
    -h|--help)   usage; exit 0 ;;
    -*)          die "unknown option $1 (try --help)" ;;
    *)           [ -z "$BRAIN" ] || die "give one brain address"; BRAIN="$1"; shift ;;
  esac
done

[ -n "$BRAIN" ] || { usage; exit 1; }
BRAIN="${BRAIN%/}"
case "$BRAIN" in
  https://*) ;;
  *) die "the brain address must start with https://" ;;
esac
case "$BRAIN" in
  *[[:space:]\"\'\\]*) die "the brain address has a character an address can't hold" ;;
esac
case "$CONNECTOR" in
  none|read|write) ;;
  *) die "--connector takes read or write" ;;
esac
printf '%s' "$COMMIT" | grep -Eq '^[0-9a-f]{40}$' || die "--commit takes a full 40-character commit id"
case "$BASE" in
  /*) ;;
  *) BASE="$PWD/$BASE" ;;
esac

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INNER="$BASE/.tapestry"
CODE="$INNER/code"
THOME="$INNER/home"
SESSION="$BASE"
CLI="$CODE/clients/cli/bin/tapestry.js"
MCP="$CODE/clients/mcp/bin/tapestry-mcp.js"
SKILL="$CODE/clients/cli/skill/SKILL.md"

# ---------------------------------------------------------------- what this machine needs
step "Checking this machine"
for tool in git node npm; do
  command -v "$tool" >/dev/null 2>&1 || die "$tool isn't installed. Install it, then run this again."
done
NODE_BIN="$(command -v node)"
NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
[ "$NODE_MAJOR" -ge 20 ] || die "Node $NODE_MAJOR is too old. The tapestry command needs Node 20 or newer."
say "git, npm and Node $NODE_MAJOR are here."

# The tapestry command, run from the code this script fetched, with this folder's own settings home.
th() { TAPESTRY_HOME="$THOME" "$NODE_BIN" "$CLI" "$@"; }

# One field of a JSON answer on stdin: `jget role`, `jget a.b`. Prints nothing when it isn't there.
jget() {
  "$NODE_BIN" -e '
    let s = "";
    process.stdin.on("data", (d) => { s += d; }).on("end", () => {
      let v;
      try { v = process.argv[1].split(".").reduce((o, k) => (o == null ? o : o[k]), JSON.parse(s)); } catch (e) { v = null; }
      process.stdout.write(v == null ? "" : String(v));
    });' "$1"
}

# ---------------------------------------------------------------- the two pages
step "Getting the assistant's pages ready"
# The folder is the one Claude Code opens, so it must be new, empty, or one this script made before.
if [ -e "$BASE" ] && [ ! -d "$INNER" ]; then
  [ -d "$BASE" ] || die "$BASE is a file. Give --dir a folder."
  [ -z "$(ls -A "$BASE" 2>/dev/null)" ] || die "$BASE already has things in it that this script didn't put there. Give --dir a new or empty folder."
fi
mkdir -p "$INNER"
# Both pages are made ready here, before the key and the person's own step, and put in the folder at the end.
# Without them the assistant has no method, so the script stops if either can't be had.
PAGES="$INNER/pages"
PAGE_NAMES="which-command-does-what.md method.md"
PAGE_ERR="$INNER/method-error.txt"
rm -rf "$PAGES" "$PAGE_ERR"
mkdir -p "$PAGES"
for f in $PAGE_NAMES; do
  if [ -f "$HERE/$f" ]; then
    cp "$HERE/$f" "$PAGES/$f" || die "couldn't copy $f from $HERE."
  elif [ "$f" = method.md ] && [ -f "$HERE/../bin/stem.js" ]; then
    # method.md is Stem's guidance as `stem guide` prints it. In Stem's repo there is no copy beside this script,
    # so the page is written from the repo's own release.
    if [ ! -d "$HERE/../node_modules" ]; then
      say "Installing what the method page needs"
      # npm warns on stderr about the Node version even when all is well, so its words go to the file.
      (cd "$HERE/.." && npm ci --omit=dev --no-audit --no-fund >/dev/null 2>"$PAGE_ERR") \
        || die "couldn't install what method.md needs. What went wrong is in $PAGE_ERR"
    fi
    # --dir: stem looks for releases/ in the folder it is run from, and this script can be run from anywhere.
    "$NODE_BIN" "$HERE/../bin/stem.js" guide --release "$STEM_RELEASE" --dir "$HERE/.." \
      >"$PAGES/$f" 2>"$PAGE_ERR" && [ -s "$PAGES/$f" ] \
      || die "couldn't write method.md. What went wrong is in $PAGE_ERR"
    rm -f "$PAGE_ERR"
  elif [ "$f" = method.md ]; then
    die "couldn't find or write method.md. Run this script from its place in the repository, or put method.md beside it."
  else
    die "$f isn't beside this script. Put it there, then run this again."
  fi
done
say "Both pages are ready."

# ---------------------------------------------------------------- the code
step "Getting the tapestry command"
if [ ! -d "$CODE/.git" ]; then
  mkdir -p "$CODE"
  git -C "$CODE" init -q
  git -C "$CODE" remote add origin "$REPO_URL"
fi
HAVE="$(git -C "$CODE" rev-parse -q --verify HEAD 2>/dev/null || true)"
FRESH=0
if [ "$HAVE" != "$COMMIT" ]; then
  say "Fetching the command's code at ${COMMIT:0:9} from $REPO_URL"
  # The command and the connector live in clients/cli and clients/mcp and need nothing else from the repo, so ask
  # for those two folders alone: under a megabyte of files where the whole repo at one commit is over a hundred.
  if git -C "$CODE" sparse-checkout set --no-cone /clients/cli/ /clients/mcp/ >/dev/null 2>&1 \
     && git -C "$CODE" fetch -q --depth 1 --filter=blob:none origin "$COMMIT" 2>/dev/null; then
    :
  else
    # An older git, or a server that won't send part of a repo: take the whole repo at that commit.
    git -C "$CODE" sparse-checkout disable >/dev/null 2>&1 || true
    git -C "$CODE" fetch -q --depth 1 origin "$COMMIT" || die "couldn't fetch the code. Check your connection and run this again."
  fi
  git -C "$CODE" checkout -q --detach FETCH_HEAD || die "couldn't put the code in place in $CODE."
  FRESH=1
else
  say "The code is already here at ${COMMIT:0:9}."
fi
[ -f "$CLI" ] || die "the code has no command at $CLI. Is --commit right?"

install_in() {
  if [ "$FRESH" -eq 1 ] || [ ! -d "$1/node_modules" ]; then
    say "Installing what $(basename "$1") needs"
    (cd "$1" && npm ci --omit=dev --no-audit --no-fund >/dev/null) || die "npm couldn't install in $1."
  fi
}
install_in "$CODE/clients/cli"
[ "$CONNECTOR" = "none" ] || install_in "$CODE/clients/mcp"

# Put `tapestry` on the PATH, unless another tapestry is already there.
real() { "$NODE_BIN" -e 'try { process.stdout.write(require("fs").realpathSync(process.argv[1])); } catch (e) {}' "$1"; }
ON_PATH=0
FOUND="$(command -v tapestry 2>/dev/null || true)"
if [ -n "$FOUND" ] && [ "$(real "$FOUND")" = "$(real "$CLI")" ]; then
  ON_PATH=1
elif [ -n "$FOUND" ]; then
  say "Another tapestry command is already on your PATH ($FOUND). Leaving it alone."
else
  if (cd "$CODE/clients/cli" && npm link >/dev/null 2>&1); then
    hash -r
    FOUND="$(command -v tapestry 2>/dev/null || true)"
    [ -n "$FOUND" ] && [ "$(real "$FOUND")" = "$(real "$CLI")" ] && ON_PATH=1
  fi
fi
if [ "$ON_PATH" -eq 1 ]; then
  say "The tapestry command is on your PATH."
else
  say "This brain's tapestry command isn't on your PATH. The assistant's folder gets its own launch command, ./tapestry, so it works there either way."
fi

# ---------------------------------------------------------------- the assistant's key
step "The assistant's key"
mkdir -p "$THOME"
chmod 700 "$THOME"
NPUB="$(th key list 2>/dev/null | "$NODE_BIN" -e '
  let s = "";
  process.stdin.on("data", (d) => { s += d; }).on("end", () => {
    try {
      const row = (JSON.parse(s).profiles || []).find((p) => p.name === process.argv[1]);
      process.stdout.write(row && row.npub ? row.npub : "");
    } catch (e) {}
  });' "$PROFILE" || true)"
if [ -n "$NPUB" ]; then
  say "This folder already has a key for the assistant."
else
  NPUB="$(th key new --profile "$PROFILE" | jget npub || true)"
  [ -n "$NPUB" ] || die "the tapestry command made no key. Run it by hand to see why: TAPESTRY_HOME=\"$THOME\" node \"$CLI\" key new --profile $PROFILE"
  say "Made a key for the assistant. It is not your key, and it stays on this machine."
fi
th --profile "$PROFILE" use "$BRAIN" >/dev/null

# ---------------------------------------------------------------- your one step
step "Your one step"
if [ "$WAIT" -eq 1 ]; then
  say "Add this key as an admin of your brain:"
else
  say "This key has to be an admin of your brain. If it isn't yet, add it:"
fi
say ""
say "    $NPUB"
say ""
say "Open your brain's Connect page in the browser where you are signed in as the brain's owner:"
say ""
say "    $BRAIN/connect"
say ""
say "Paste the key under \"Your assistant's key\" and press \"Add the key\"."
say ""
if [ "$WAIT" -eq 1 ]; then
  if { : </dev/tty; } 2>/dev/null; then
    printf 'Press Enter here once the key is added. ' >/dev/tty
    read -r _ </dev/tty || true
  else
    say "No terminal to wait on. Add the key, then run this again with --no-wait."
    exit 0
  fi
fi

# ---------------------------------------------------------------- checking the connection
step "Checking the connection"
ERR="$(mktemp)"
trap 'rm -f "$ERR"' EXIT
# A sign-in made before the key was an admin stays refused, so start from a clean one.
th --profile "$PROFILE" logout >/dev/null 2>&1 || true
WHO="$(th --profile "$PROFILE" whoami 2>"$ERR" || true)"
ROLE="$(printf '%s' "$WHO" | jget role)"
# A key that isn't an admin is answered two ways: a role of "neither", or a refusal to sign in.
[ -n "$ROLE" ] || [ "$(printf '%s' "$WHO" | jget code)" != "sign-in-required" ] || ROLE="neither"
case "$ROLE" in
  admin|owner|"owner or admin")
    say "Signed in to $BRAIN as: $ROLE." ;;
  neither)
    die "this key isn't an admin of the brain yet. Add it on the page above, then run this again with --no-wait." ;;
  *)
    [ -s "$ERR" ] && cat "$ERR" >&2
    [ -n "$WHO" ] && say "$WHO"
    die "couldn't sign in to $BRAIN. Check the address, and that the key is added as an admin, then run this again with --no-wait." ;;
esac

WIRE="$(th --profile "$PROFILE" rules check-wire 2>"$ERR" || true)"
TIGHT="$(printf '%s' "$WIRE" | jget data.tight)"
[ -n "$TIGHT" ] || TIGHT="$(printf '%s' "$WIRE" | jget tight)"
case "$TIGHT" in
  true)  say "The brain's own check says everything is in order." ;;
  false) say "The brain's own check found something out of order. Ask the assistant to run: tapestry rules check-wire" ;;
  *)     say "Couldn't read the brain's own check. Ask the assistant to run: tapestry rules check-wire" ;;
esac

# The pages are for one release of the method. A brain that doesn't hold it, because it isn't set up yet or is an
# older one, can't be built on by them, so look both procedures up by their whole names before the folder is made.
method_held() {  # prints yes, hidden, no or unknown for one name
  local out kept left
  out="$(th --profile "$PROFILE" graph resolve --ref "$1" 2>/dev/null || true)"
  kept="$(printf '%s' "$out" | jget data.kept)"
  [ -n "$kept" ] || kept="$(printf '%s' "$out" | jget kept)"
  left="$(printf '%s' "$out" | jget data.leftOut)"
  [ -n "$left" ] || left="$(printf '%s' "$out" | jget leftOut)"
  case "$kept" in
    ''|*[!0-9]*) printf unknown ;;
    0) case "$left" in ''|0|*[!0-9]*) printf no ;; *) printf hidden ;; esac ;;
    *) printf yes ;;
  esac
}
HELD=yes
for name in "building a graph from sources" "answering from a graph"; do
  ONE="$(method_held "$name")"
  if [ "$ONE" = no ]; then HELD=no; break; fi
  if [ "$ONE" != yes ] && [ "$HELD" = yes ]; then HELD="$ONE"; fi
done
case "$HELD" in
  yes)    say "The brain holds the method the assistant's pages are for." ;;
  no)     die "this brain doesn't hold the method this kit is for. If the brain is new, open $BRAIN/explorer and run both installs, then run this again with --no-wait. An older brain needs a fresh start before this kit fits it." ;;
  hidden) say "The brain holds the method, but the assistant's key can't see it. Tell the person who gave you this kit before you build." ;;
  *)      say "Couldn't check that the brain holds the method. Ask the assistant to look up \"answering from a graph\" before you build." ;;
esac

# ---------------------------------------------------------------- the folder to open
step "The assistant's folder"
mkdir -p "$SESSION/.claude/skills/tapestry-operations" "$SESSION/notes"
[ -f "$SKILL" ] && cp "$SKILL" "$SESSION/.claude/skills/tapestry-operations/SKILL.md"
for f in $PAGE_NAMES; do
  mv "$PAGES/$f" "$SESSION/$f" || die "couldn't put $f in $SESSION."
done
rm -rf "$PAGES"
# An earlier version of this script called the method page stem-page.md.
rm -f "$SESSION/stem-page.md"

SESSION="$SESSION" THOME="$THOME" PROFILE="$PROFILE" BRAIN="$BRAIN" CLI="$CLI" MCP="$MCP" \
NODE_BIN="$NODE_BIN" CONNECTOR="$CONNECTOR" "$NODE_BIN" -e '
  const fs = require("fs"), path = require("path"), e = process.env;
  const put = (name, text) => fs.writeFileSync(path.join(e.SESSION, name), text);
  put(".claude/settings.json", JSON.stringify({
    env: { TAPESTRY_HOME: e.THOME, TAPESTRY_PROFILE: e.PROFILE },
    permissions: { deny: ["Read(./.tapestry/home/**)"] },
  }, null, 2) + "\n");

  // The launcher: the command with this brain and this key set, for any assistant. \u0027 is a single quote.
  const quoted = (s) => "\u0027" + s.replace(/\u0027/g, "\u0027\\\u0027\u0027") + "\u0027";
  const launcher = path.join(e.SESSION, "tapestry");
  put("tapestry", [
    "#!/bin/sh",
    "# Written by connect-assistant.sh, which writes it again each time it runs.",
    "# This brain and the assistant\u0027s key, whatever else the environment holds.",
    `export TAPESTRY_HOME=${quoted(e.THOME)}`,
    `export TAPESTRY_PROFILE=${quoted(e.PROFILE)}`,
    `export TAPESTRY_INSTANCE=${quoted(e.BRAIN)}`,
    "unset TAPESTRY_KEY_FILE TAPESTRY_SECRET_KEY TAPESTRY_SIGNER TAPESTRY_PUBKEY",
    `exec ${quoted(e.NODE_BIN)} ${quoted(e.CLI)} "$@"`,
  ].join("\n") + "\n");
  fs.chmodSync(launcher, 0o755);

  const mcpFile = path.join(e.SESSION, ".mcp.json");
  if (e.CONNECTOR === "none") {
    if (fs.existsSync(mcpFile)) fs.unlinkSync(mcpFile);
  } else {
    const env = { TAPESTRY_INSTANCE: e.BRAIN, TAPESTRY_HOME: e.THOME, TAPESTRY_PROFILE: e.PROFILE,
      TAPESTRY_MCP_WRITES: e.CONNECTOR === "write" ? "phase-2" : "off" };
    put(".mcp.json", JSON.stringify({ mcpServers: { tapestry: { command: e.NODE_BIN, args: [e.MCP], env } } }, null, 2) + "\n");
  }

  const lines = [
    "# This folder is connected to a brain",
    "",
    `The brain is at ${e.BRAIN}. It is a private graph of what its owner has told it. The \`tapestry\` command in this folder is signed in to it with a key of the assistant\u0027s own.`,
    "",
    "- A question about the owner\u0027s life, plans, work or notes goes to this brain first, and `tapestry` is the only way to it. Any other memory, command or connector on this machine is not this brain, whatever it is called: use it only after `tapestry`, and say that you did.",
    `- Run the command as \`./tapestry\` from this folder. It is the \`tapestry\` command with this brain and the assistant\u0027s key already set, and it works the same in any assistant. Wherever a page says \`tapestry\`, use \`./tapestry\`, or \`${quoted(launcher)}\` from another folder.`,
    "- Search the brain, follow the links, and name the note each fact came from. Say plainly what the brain doesn\u0027t hold, and mark a guess as a guess.",
    "- To answer, run `graph search` and read its names and passages. Then run `graph walk` from the keys you found, up to 100 in one call, and `graph list-relationships` for one entry\u0027s own links. `graph describe-node` reads one entry a call, so keep it for the few your answer rests on.",
    "- Before you read from the brain or write to it, read `method.md` and `which-command-does-what.md` in this folder, in full. They are the method and the commands.",
    "- The brain and the pages in this folder are the authority. If a note saved in your own memory disagrees with them, follow the brain and the pages, and say which note was stale.",
    "- Before the first write of a session, run `tapestry whoami` and `tapestry rules check-wire` and say what they answer. Say then, too, that the brain is hosted, so the people who run its server can read what you add.",
    "- Before you build from a new source, search for the names it uses, several to a search, and walk from what you find. Don\u0027t read the whole brain first.",
    "- Write with one writer at a time, in batches of about 15 entries, the size that has been tried. A claim and its source are one entry, though they take two steps. A writing call costs seconds however many entries are in it, and more as the brain grows, so make fewer, fuller calls. Never run two writing commands at once: the brain has little spare memory, and several writers at once can stop its database.",
    "- Look up every name before you use it, a name you changed to avoid a clash included. If a write answers `already-exists`, stop and read that entry before you write to that name again: the next write would change the earlier entry. `graph history` with `--node <key>` shows what a write changed and the old values.",
    "- A write that times out, or that answers `outcome-unknown`, may have been saved. Read back before you send it again.",
    "- To check your own work, use `graph list-elements`, `graph search` and `graph list-misfits`. Don\u0027t read every entry back.",
    "- Notes to build from are in `notes/`.",
    "- `.tapestry/` in this folder holds the command\u0027s code and the assistant\u0027s key. Leave it out of searches, and never open what is in `.tapestry/home`.",
  ];
  if (e.CONNECTOR !== "none") lines.push("- The `tapestry` connector in this folder reaches the same brain. Use either; the command can do more.");
  lines.push("", "Written by connect-assistant.sh, which writes it again each time it runs.");
  put("CLAUDE.md", lines.join("\n") + "\n");
'

say "Ready: $BASE"

step "What to do now"
say "1. Put three or four notes into $SESSION/notes"
say "   Use notes you'd show the people who run the server."
say "2. In Claude Code, start a session on $BASE and allow the tapestry command when it asks."
say "3. Say: Build a graph in my brain from the notes in the notes folder."
say ""
say "To undo all of this: remove the key on the brain's Connect page, then delete $BASE"
[ "$ON_PATH" -eq 1 ] && say "and run: npm unlink -g tapestry-operations-cli"
exit 0
