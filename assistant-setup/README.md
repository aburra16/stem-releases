# Connect an assistant to your brain

One script sets up your machine. You do one thing by hand: add a key on your brain's Connect page.

## Before you start

- Your brain's address, such as `https://<name>.tapestry.ninja`, and a browser where you're signed in to it as its owner.
- A brain that has been through Set up. Open `<address>/explorer`; if it shows the Set up page, run both installs there first.
- `git`, `npm` and Node 20 or newer. It has been tried on Node 22 and 24.
- Claude Code. The desktop app's Code tab works.

Run the script from this folder. It puts two pages into the assistant's folder: `which-command-does-what.md`, and `method.md`, the brain's method.

## Run it

```bash
bash connect-assistant.sh https://<name>.tapestry.ninja
```

In order, it:

1. Gets the assistant's two pages ready. If `method.md` isn't in this folder, the script writes it. That needs one small package and the few it depends on, which the script installs beside this folder the first time.
2. Fetches the `tapestry` command's code at one fixed commit, about 2 MB, and installs the command from it.
3. Makes a key for the assistant. It isn't your key, and it stays on this machine.
4. Prints that key and the address of your brain's Connect page, then waits.
5. After you add the key and press Enter, signs in, runs the brain's own check, and looks up the brain's method. If the brain doesn't hold the method this kit is for, it stops and says so.
6. Fills `~/tapestry-assistant`, the folder you open in Claude Code.

If it stops because the key isn't an admin yet, add the key and run the same line with `--no-wait` on the end. Running it again keeps the key and the folder.

## Then

1. Put three or four notes into `~/tapestry-assistant/notes`. The people who run the server can read a hosted brain, so pick notes you'd show them.
2. In Claude Code, start a session on `~/tapestry-assistant`. Allow the `tapestry` command when it asks.
3. Say "Build a graph in my brain from the notes in the notes folder." Afterwards, ask it things the notes answer, and one thing they don't.

## What this doesn't connect

The script sets up Claude Code on this one folder. The Chat tab doesn't know your brain, and neither does Claude Code opened on another folder. Ask your questions in a session on `~/tapestry-assistant`.

## Another assistant

The folder is built for Claude Code and tried with it. One other assistant has been tried with it too. An assistant that reads `CLAUDE.md` and can run commands can use the folder by running `./tapestry` there.

Opening the folder in another assistant connects that assistant to your brain. It can read and change the whole brain through `./tapestry`, and what it reads goes to the company that runs that assistant.

The assistant's key is an admin's key, so whoever reads it can read your whole brain. Claude Code is set to refuse to open the folder that holds the key. When that was tried on a made-up key, Claude Code refused with its file tools and with plain shell commands, and a small program that opened the file got through. Another assistant has only the line in `CLAUDE.md` that asks it not to open that folder. If your brain holds anything private, use Claude Code.

## The connector

Add `--connector read` to the line and the folder also gets the connector, which the assistant can use in place of the command. With `--connector write` it may add and change entries too. It can make a new kind of thing as well. The command can do more than the connector: only the command puts one kind of thing under another, renames a kind, deletes, or runs a batch.

## What it touches

Everything goes into `~/tapestry-assistant`, or the folder you give with `--dir`. Give `--dir` a new or empty folder: the script stops if it finds files there that it didn't make. A folder an earlier version of the script set up is fine: run the script on it again, and it replaces the old pages.

| In the folder | What it is |
|---|---|
| `CLAUDE.md`, `.claude` | The assistant's instructions and settings |
| `method.md`, `which-command-does-what.md` | The two pages the assistant reads first |
| `tapestry` | The command the assistant runs to reach your brain, with the assistant's key already set |
| `notes` | Your notes |
| `.tapestry` | Hidden. The code the command runs from, and the assistant's key and sign-in |

Outside that folder there's the `tapestry` command on your PATH, put there by `npm link`. If the script had to write `method.md`, there are also the packages from step 1, in a `node_modules` folder beside this one. If another `tapestry` is already on your PATH the script leaves it alone, and the assistant uses the one in its folder.

## Undo

Remove the key on the brain's Connect page, delete `~/tapestry-assistant`, and run `npm unlink -g tapestry-operations-cli`.

## If the key may have been read

Remove the key on the brain's Connect page. That ends its access. Then delete `.tapestry/home` in the assistant's folder and run the script again. It makes a new key and asks you to add it.

## Known rough edges

- A slow write can come back as "outcome unknown" though the brain saved it. The folder's instructions tell the assistant to read back before sending again.
- A hosted brain has little spare memory. Several writers at once can stop its database for a minute, so the folder's instructions tell the assistant to write with one writer, about 15 entries at a time.
- A new brain's front page is Brainstorm search. Set up is at `/explorer`.
