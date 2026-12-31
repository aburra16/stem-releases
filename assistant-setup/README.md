# Connect an assistant to your brain

One script sets up your machine. You do one thing by hand: add a key on your brain's Connect page.

## Before you start

- Your brain's address, such as `https://<name>.tapestry.ninja`, and a browser where you're signed in to it as its owner.
- A brain that has been through Set up. Open `<address>/explorer`; if it shows the Set up page, run both installs there first.
- `git`, `npm` and Node 20 or newer. It has been tried on Node 22 and 24.
- `curl`, if you paste the line below.
- Claude Code. The desktop app's Code tab works.

You can paste one line into Terminal, or run the script from a copy of this folder. Either way it puts two pages into the assistant's folder: `which-command-does-what.md`, and `method.md`, the brain's method.

## Run it

Paste this line into Terminal, with your brain's address at the end. It needs no copy of this folder.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/aburra16/stem-releases/ea9779c523b8acdcf2e9f1bb09f25a8042bc7dda/assistant-setup/connect-assistant.sh) https://<name>.tapestry.ninja
```

The line fetches this script from the public kit at one fixed version. The script fetches its two pages from the kit, also at a fixed version, and checks each one against a fingerprint written in the script before using it. It fetches the command's code at one fixed commit.

If you have a copy of this folder, you can run the script from it instead:

```bash
bash connect-assistant.sh https://<name>.tapestry.ninja
```

In order, it:

1. Gets the assistant's two pages ready. A page that is in this folder is copied. If `method.md` isn't there but the program that writes it is, one folder up in `bin`, the script writes the page. That needs one small package and the few it depends on, which the script installs beside this folder the first time. Any other missing page is fetched from the public kit and checked.
2. Fetches the `tapestry` command's code at one fixed commit, about 2 MB, and installs the command from it.
3. Makes a key for the assistant, or uses the one this machine already has for this brain. It isn't your key. It stays on this machine, outside the assistant's folder.
4. Tells you who can read a brain that runs on a server, prints the key to add and the address of your brain's Connect page, then waits.
5. After you add the key and press Enter, signs in, runs the brain's own check, and looks up the brain's method. If the brain doesn't hold the method this kit is for, it stops and says so.
6. Fills `~/tapestry-assistant`, the folder you open in Claude Code.

If it stops because the key isn't an admin yet, add the key and run the same line with `--no-wait` on the end. If you pasted the line, paste it again and add `--no-wait` after the address. Running it again keeps the key and the folder. If you used `--new-key`, leave it off the second time, or you get one more key.

## Then

1. Put three or four notes into `~/tapestry-assistant/notes`. If your brain runs on a server, the people who run that server can read what is stored on it, so use notes you'd be fine with them seeing.
2. In Claude Code, start a session on `~/tapestry-assistant`. Allow the `tapestry` command when it asks.
3. Say "Build a graph in my brain from the notes in the notes folder." Afterwards, ask it things the notes answer, and one thing they don't.

## What this doesn't connect

The script sets up Claude Code on this one folder. The Chat tab doesn't know your brain, and neither does Claude Code opened on another folder. Ask your questions in a session on `~/tapestry-assistant`.

## Another assistant

The folder is built for Claude Code and tried with it. One other assistant has been tried with it too. The folder's instructions are in two files with the same text, `CLAUDE.md` and `AGENTS.md`. An assistant that reads either one and can run commands can use the folder by running `./tapestry` there.

Opening the folder in another assistant connects that assistant to your brain. It can read and change the whole brain through `./tapestry`, and what it reads goes to the company that runs that assistant.

The assistant's key is an admin's key, so whoever reads it can read your whole brain. A key can leave a machine by accident, when a folder is synced, zipped, shared, put under git or taken in whole by a tool. The assistant's folder holds no key, so sharing that folder doesn't share the key.

An assistant that can run commands can still read the key on purpose. Claude Code is set to refuse to open the place where the key is kept. When that was tried on a made-up key, Claude Code refused with its file tools and with plain shell commands, and a small program that opened the file got through. Another assistant has only the line in its instructions that asks it not to look for the key. If your brain holds anything private, use Claude Code.

## The connector

Add `--connector read` to the line and the folder also gets the connector, which the assistant can use in place of the command. With `--connector write` it may add and change entries too. It can make a new kind of thing as well. The command can do more than the connector: only the command puts one kind of thing under another, renames a kind, deletes, or runs a batch.

## What it touches

The assistant's folder is `~/tapestry-assistant`, or the one you give with `--dir`. Give `--dir` a new or empty folder: the script stops if it finds files there that it didn't make. A folder an earlier version of the script set up is fine: run the script on it again, and it replaces the old pages and moves the key out of the folder. Close any assistant session that is open on the folder first.

| In the folder | What it is |
|---|---|
| `CLAUDE.md`, `AGENTS.md` | The assistant's instructions, the same text in both |
| `.claude` | Settings for Claude Code, and its manual for the command |
| `method.md`, `which-command-does-what.md` | The two pages the assistant reads first |
| `tapestry` | The command the assistant runs to reach your brain, with the assistant's key already set |
| `notes` | Your notes |
| `.tapestry` | Hidden. The code the command runs from |

The assistant's key and sign-in are outside that folder, in `~/.config/tapestry-assistant/`, in a folder named after your brain's address. There is one for each brain, shared by every folder you set up for that brain.

Also outside it is the `tapestry` command on your PATH, put there by `npm link`. If the script had to write `method.md`, there are also the packages from step 1, in a `node_modules` folder beside this one. If another `tapestry` is already on your PATH the script leaves it alone, and the assistant uses the one in its folder.

## Undo

1. Remove the key on the brain's Connect page.
2. Delete `~/tapestry-assistant`.
3. Delete the brain's folder under `~/.config/tapestry-assistant`. If you set up other folders for the same brain, they stop working too.
4. Run `npm unlink -g tapestry-operations-cli`.

## If the key may have been read

Remove the key on the brain's Connect page. The key stops being an admin, and anything it already has open may keep working until it closes.

Then run the script again with `--new-key`. If you pasted the line, paste it again and add `--new-key` after the address. From a copy of this folder:

```bash
bash connect-assistant.sh https://<name>.tapestry.ninja --new-key
```

It makes a new key in place of the old one, prints the old public key so you can check it's gone from the Connect page, and asks you to add the new one. If you set the folder up with `--dir` or `--connector`, give them again.

## Known rough edges

- A slow write can come back as "outcome unknown" though the brain saved it. The folder's instructions tell the assistant to read back before sending again.
- A hosted brain has little spare memory. Several writers at once can stop its database for a minute, so the folder's instructions tell the assistant to write with one writer, about 15 entries at a time.
- A new brain's front page is Brainstorm search. Set up is at `/explorer`.
