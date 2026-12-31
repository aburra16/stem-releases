# Which command does what Stem asks

## Where you are

This page is for Stem release 1.2.0 on firmware v2, which this brain runs. Stem's page, `method.md`, is your method and the `tapestry` skill is your manual for the commands. This note tells you which command does each thing the page asks. Every operation below is called as `./tapestry <group> <operation>`, from the assistant's folder; where only a name stands, the group is `graph`. Where another page writes `tapestry`, run `./tapestry`. Put single quotes around every key, since it holds a `#`.

## Start here

Stem has two procedures: "building a graph from sources", `stem#400679`, and "answering from a graph", `stem#401461`. When the page isn't at hand, read the rules from the graph:

1. `./tapestry graph describe-node --node 'stem#400679'` gives what a node says of itself.
2. `./tapestry graph list-relationships --node 'stem#400679' --type IS_A_STEP_OF --direction in` lists its steps. `STARTS_WITH`, out of the procedure, gives the first one, and `CAN_BE_FOLLOWED_BY`, out of a step, the next. The steps are named "step N of …", so their order shows in the names.
3. A step's entry holds only its title. Its text is on the act it asks for: `./tapestry graph list-relationships --node <step> --type ASKS_FOR --direction out`, then `describe-node` on that act. Each step has one.
4. `./tapestry graph list-relationships --node 'stem#401305' --type CAN_COME_UP_IN --direction in` lists what can come up in step 1. Use the step's own key for the others.
5. The same command on a situation, with `--direction out` and no type, shows the acts it `PRESCRIBES` or `FORBIDS`. The forms that end in `_UNLESS_EXCEPTED` are rules as well. Read each act with `describe-node`.

Don't search for a guide: search finds only word entries for that.

## Words that differ

| Stem says | The stack says |
|---|---|
| instance of a concept | an element of the concept's superset. The commands say `create-element --concept` |
| a kind of | the narrower superset under the wider one, plus a `SUBSUMES` link |
| relation | relationship type |
| slot, field | property |
| plain fact | a relationship, or a value in a field |
| claim | an element of `claim` or of a kind of claim. A plain relationship isn't one |
| frame | a kind of claim with slots and a period. Stem brings five; look for one that fits before you make your own under `claim` |
| entry | any node |
| source | a file, a page or a person. In `enumerate --source` the stack means where a field's values come from |

## The map

A value that names a node is written `tapestry:<key>`, as in `"source":"tapestry:local#10000000"`. "Make" means `create-element --concept <key> --name <name> --fields '<JSON>'`. "Link" means `add-relationship --from <key> --to <key> --type <TYPE>`. A description goes in `--fields` too, as `"description"`.

| Stem's act | The commands, in order | Watch |
|---|---|---|
| Making a source of each file or page | Make in `stem#401405`; fields `location`, `when` | `when` names a period, so make the period first |
| Looking for what is there | `lookup-name --name <name> --concept <key>` for a thing, `--of concepts` for a concept; `search --q <words>` for other words | Do it before every make. For a new source, do it for all its names first: see "Before you build from a new source" below |
| Reading every claim about an entry | No link runs from a thing to the claims that name it: a claim holds the thing's key in a field. `search --q <the number in the thing's key> --concept 'stem#401413'` looks in the fields of every claim and every case. If it misses a claim you know is there, page `list-elements --concept 'stem#401413' --limit 200`, pick by name, and read the ones you picked with `describe-node` | Try the search once on a claim you have just made, so you know whether to trust it. Keep only the hits that hold the whole key in a field. Don't search by the thing's name: a case is named by what changes, not by who |
| Making a concept (a kind, an act, a situation, a trait) | `create-concept --name <singular> --description <text>`, then the next row | Keep both keys from the answer: `conceptHeader` and `nodes.superset`. Put it under a kind before you make its instances, under thing if nothing nearer fits: `link-set --parent 'stem#400723'`, which is thing's superset (thing itself is `stem#400722`). Many slots take only instances of thing |
| Stating a kind-of edge and linking the supersets | `link-set --set <narrow superset> --parent <wide superset>`, then link wide concept to narrow concept, `SUBSUMES` | `describe-concept` gives a concept's superset. An element made before the link lacks the wider section: `add-to-concept --node <key> --concept <wide concept>` |
| Linking the supersets alone | The `link-set` only | No `SUBSUMES` |
| Stating a condition; one condition that holds both | Make in `stem#400835`, then link condition to concept, `IS_A_CONDITION_OF` | One condition each, or one with "or" in its words |
| Stating conditions complete | `add-to-concept --node <concept> --concept 'stem#400747'` | After the conditions |
| Keeping an example or a phrase in words | `update-concept --concept <key> --description <text>` for a concept, `update-node --node <key> --concept <its kind> --description <text>` for a thing | It replaces the old text, so send all of it |
| Declaring a relation node | Make in `99001`; fields `alias`, `description`. Link the first concept's superset to it, `IS_THE_DOMAIN_OF`, and the second's, `IS_THE_RANGE_OF`. For the inverse, `IS_THE_INVERSE_OF`. For the reads-through mark, `add-to-concept --concept 'stem#400688'` | Read `list-relationship-types` first: its answer lists them under `types`, each with its name in `type`. Links use the alias; fields use the node's key |
| Stating a lift, strict or unless excepted | Declare the lifted relation, link it to the base relation with `IS_THE_LIFT_OF` or `IS_THE_UNLESS_EXCEPTED_LIFT_OF`, then link the kind to the thing with it | Stem's rule relations have their lifts already |
| Declaring a frame | `create-concept`; `link-set --parent 'stem#401414'`; link `stem#401413` to it, `SUBSUMES`; for each slot `add-property --concept <frame> --name <slot> --type string --required true`; then `enumerate --property <slot key> --source <concept>` | Leave `--required` out for the period slot, and give it `stem#401343` as its source. Finish the frame before its first case |
| Placing by a class thread; giving a trait | Make in the concept. For a thing that is there, `add-to-concept --node <key> --concept <key>` | `already-exists` means that name is taken in that concept and nothing was saved: see whether it is the same thing |
| Stating what a thing is recorded from | Link thing to source, `IS_RECORDED_FROM` | Not for a period, a quantity, a lexicon entry or a claim |
| Stating a fact plainly | Link the two, or `update-node --node <key> --concept <kind with the field> --fields '<JSON>'` | A thing is nearly always in more than one concept, so say whose field it is. A misspelled field is saved without a word, so read it back |
| Stating a claim, or one that says no | Make in `stem#401417`; fields `subject`, `relation`, `object`. Then `update-node --node <claim> --concept 'stem#401413' --fields '{"source":…,"where":…,"holds":true,"recorded":"YYYY-MM-DD"}'` | Always both. The first saves a claim with no source and doesn't refuse. A no is `"holds":false`. Leave `fingerprint` empty. Look the name up first, with `lookup-name --name <name> --concept 'stem#401417'`: `repeat` is the claim that already has it. On `already-exists`, stop and read that claim, and don't send the second write, which would change it. If another source says the same, make a new claim with "second" after the name, and look that name up too |
| Joining claims that disagree | Link claim to claim, `DISAGREES_WITH` | Once for each pair |
| Stating a frame instance with a period slot | Make in the frame, with its slots as fields; then the same second write as a claim | Being located `stem#400468`: `thing`, `place`. Being in a state `stem#401440`: `thing`, `state`. Keeping `stem#400302`: `thing`, `keeper`. Time in a group `stem#400543`: `member`, `group`, `role`. Going by a name `stem#401358`: `bearer`, `knownAs`, `usedBy`. Each has `when` too, and a misspelled `when` is lost without a word |
| Closing the old case and stating a new one | (a) The old case's period: if it has none, make one in `stem#401343` with no `finishes` and set it as `when` on the case. If it has one with a date, leave that period alone, make a period of the case's own with the same `starts` and no `finishes`, and set it as `when` on every claim of that case, one `update-node --concept <frame>` each. (b) Make the new case in the frame, both writes, with a period of its own that has no `starts`. (c) Link the old case's own period to the new case's period, `PRECEDES` | The old case stays, with its source. Never write a finish onto a period that has a date, and never link that period with `PRECEDES`. Where the source gives the day the new case starts, read the page: for a fact that holds one value at a time, that day is the old case's finish too |
| Making a period or a quantity | Make in `stem#401343`, fields `starts`, `finishes`; or in `stem#401192`, fields `amount`, `unit` | Not `start` or `finish`, which are retired. A limit goes in the quantity's name |
| Stating a happening and when it was, or what it is set for | Make in its kind; link to the period, `HAPPENS_DURING` or `IS_SET_FOR`; then `IS_DONE_BY`, `IS_DONE_TO` | For order in a story, `IS_FOLLOWED_BY`. For a reason, `BRINGS_ABOUT` |
| Stating a recurrence | Make in `stem#400941`; fields `what`, `every`, `calendar`, `when`; then the second write | `what` is a concept. Days `stem#400663`, weeks `stem#400067`, months `stem#400240`, years `stem#400633` |
| Stating a group and who is in it | Make in `stem#401248`; a case of time in a group for each member. For a role, make its concept, then `add-to-concept --node <role> --concept 'stem#401260'` | The role must be in `role` before a case names it |
| Stating what a name is for | Make in `stem#400923`; link entry to thing, `IS_AN_ENTRY_FOR`. For a name used for a while, make the word in `stem#400184`, then a case of going by a name | Its slot `knownAs` takes the spelled word, not the entry |
| Keeping someone's words as a saying | Make in `stem#400915`, field `words`; link `IS_DONE_BY`, `IS_SAID_TO` | Use `--fields-file <path>` for long text |
| Stating something within its context; a view | Make the context in belief `stem#400759`, plan `stem#400087`, story `stem#400589`, supposition `stem#400984`, or `stem#401233` for a wish. Link it to its holder, `IS_HELD_BY`. A thing only there links to it, `IS_ONLY_IN`. A claim names it in `context`, in the second write | Without the link or the field, it reads as outright |
| Stating a list of states; setting the field | A concept under state, `stem#401434`; make each state in it; link `CAN_CHANGE_TO`, `LEADS_TO_THE_STATE`; `add-to-concept` to `stem#401427` for a terminal one. For the field, `add-property` and `enumerate` on the kind | State the case first, then set the field with `update-node` |
| Stating a same-as edge | Link the two, `IS_THE_SAME_AS` | No operation here merges nodes |
| Recording a revision | Make in `stem#400773`; fields `new`, `old`, `who`, `when`; then the second write | Both versions stay |
| Replacing what a source said; a plain fact in place of claims | State the new. Then take out the old: `remove-relationship` with the same three inputs, `update-node` with the field's value as `null`, `delete-node --node <claim>`, or `remove-from-concept` | Run `delete-node` with `--dryRun` first. It doesn't look for fields that name the node |
| Stating a rule or a suggestion | Link the situation concept to the act concept: `PRESCRIBES`, `FORBIDS` or `POINTS_TO`, each also with `_UNLESS_EXCEPTED` | From concept to concept, never from an instance. "Someone is acting" is `stem#400142`, an act goes under `stem#401082` |
| Stating that a rule doesn't hold | Make the narrower situation; then a claim with `holds` false, the situation as `subject`, the strict rule's key as `relation`, the act as `object` | Prescribes `stem#400381`, forbids `stem#401390`, points to `stem#401106` |
| Stating who an act is only for | Link act concept to role concept, `IS_ONLY_FOR` | Put the role in `role` too |
| Stating a procedure and its steps | Make in `stem#401251`, and each step in `stem#400457`; link `IS_A_STEP_OF`, `ASKS_FOR`, `STARTS_WITH`, `CAN_BE_FOLLOWED_BY`, `IS_TAKEN_BY`, `IS_TAKEN_WHEN` | `STARTS_WITH` runs from the procedure, `ASKS_FOR` to an act concept |
| Recording an open question | Make in `stem#400200`, field `question`; link `IS_ABOUT`, `IS_LEFT_OPEN_BY` | Only when the user leaves it open |
| Recording the user's ruling | Make the user in `stem#401215`; `add-to-concept` to `stem#401405`; a claim with that node as `source`; `DISAGREES_WITH` to what it overrules | The notes' claims stay |
| Reporting a conflict; asking the user | No command | Say it in chat, in everyday words |

## Keys and names

Operations take keys. A firmware node's key is a number (`99001`), a Stem node's is `stem#400679`, and what you make gets `local#` and a number. The answer to a make gives it under `data`, as `data.element.tapestryKey`, `data.concept.conceptHeader` or `data.property.property`; keep it. To find it again, use `lookup-name`, or `resolve --ref <name>`. A name can fit several nodes, so check which one you have.

## What `create-concept` answers

```
{ "success": true, "data": {
    "outcome": "created",
    "concept": {
      "conceptHeader": "local#1",
      "nodes": { "conceptHeader": "local#1", "superset": "local#2", … },
      "address": "…", "names": { "singular": "garden tool", "plural": "garden tools" },
      "slug": "garden-tool", "key": "gardenTool", "description": "…", "hasLetter": false, "firmware": false },
    "properties": [ … ], "differs": [], "similar": [], "moreSimilar": false, "note": "…",
    "cacheOutOfDate": false, "cacheNotRebuilt": [], "change": {…} } }
```

The new concept's key is `data.concept.conceptHeader`, and its superset's is `data.concept.nodes.superset`. There is no `element` and no `tapestryKey` at the top of `data`. `data.concept.key` isn't a key you can pass to an operation: it is the name that the fields of the concept's instances are filed under.

`outcome` has two values, and both come with `"success": true`:

- `created`: the concept is new.
- `already-exists`: a concept made here with that name is there, and nothing was changed. `concept` is that earlier concept, in the same shape, `properties` is empty and `change` is null. `differs` lists each input you gave that the concept doesn't hold, as `input`, `given` and `holds`. If `concept.firmware` is true, the concept is the firmware's own.

A new name can still be refused, when it gives the same `key` as another concept here, as "web 3" does after "web3". Then the answer is `"success": false` with `"code": "key-in-use"`, there is no `data`, and `holder` gives the other concept's `tapestryKey`, `name` and `key`.

`similar` lists concepts with a name close to yours, each with its key as `concept` and the reason as `match`. They don't stop the write, so read the list each time.

The connector's `graph_create_concept` answers the same JSON, as text.

## When a write is refused

A refused write saves nothing.

- `broken-end`: the strict check found that the write would break a rule of the graph. Read `brokenEnds` for the rule and the node, and put right what it names first.
- `undeclared-type`: look in `list-relationship-types` for Stem's own relation. If none fits, declare one as in the map; the refusal gives the exact call.
- `reserved-type`: another operation makes that link. The refusal names it.
- `retired-concept`: the concept takes nothing new. Read it with `describe-node` and use what replaced it.
- `firmware-concept` or `firmware-node`: it is locked. Make a concept of your own under it.
- `invalid-fields` or `value-not-allowed`: fix the value it names. Don't pass `tolerate`.

## Before you build from a new source

Don't read the whole brain to learn what it holds. That is a call an entry, and it takes longer after every build.

1. List the names the source uses, then search for several at once: `search --q '<names>' --limit 200` takes up to 300 characters and answers the entries that hold any of the words. A common name can match much of the brain, so add `--concept <key>` to keep to one concept. No option narrows a search by field, but each match says which `field` it matched in. `lookup-name --name <name>` settles one name.
2. `walk --from <key> --from <key>` takes up to 100 keys and answers what is linked to them, each entry with its name and the link that reached it. Claims have no link to the thing they are about, so find those with the search in "Reading every claim about an entry".
3. Open with `describe-node --view lean` only the entries you will add to or change.

## Many things at once

`batch --steps-file steps.json` runs up to 500 steps, all or nothing. A step is `{"op":…,"as":…,"inputs":{…}}`, and `op` is `create-element`, `add-relationship`, `remove-relationship`, `update-node` or `update-concept`. Making a kind, or putting it under a wider one, can't be a step: run `create-concept` and `link-set` each as its own call, one at a time, before the batch that makes the kind's instances. A later step can use `{"ref":"<label>"}` for a thing made under that label in `as`, but only where an input takes a key, never inside `fields`. So make things and their links in one batch, take the keys from `labels` in the answer, and make the claims about them in a second. A claim's two writes go in one batch, as two steps, and the claim still counts as one entry:

```
{"op":"create-element","as":"c1","inputs":{"concept":"stem#401417","name":"…","fields":{"subject":"tapestry:<key>","relation":"tapestry:<key>","object":"tapestry:<key>"}}}
{"op":"update-node","inputs":{"node":{"ref":"c1"},"concept":"stem#401413","fields":{"source":"tapestry:<key>","where":"…","holds":true,"recorded":"YYYY-MM-DD"}}}
```

Look up every name before you put it in a batch, a name you have changed to avoid a clash included. A batch doesn't stop at a name that is taken: the first step answers `already-exists`, `c1` then means the earlier claim, and the second step gives that claim your new source. So read each step's `outcome` in the answer, at `data.steps[n].data.outcome`. If one says `already-exists`, stop and read that entry before you write to that name again. `history --node <key>` lists each field a write changed, with the old value as `was` and the new one as `now`. Put the old values back with `update-node`.

A label in `as` takes no space. Keep a batch to about 15 entries, and never run two writing commands at once: a hosted brain has little spare memory, and several writers at once can stop its database. A writing call costs seconds however many entries are in it, and more as the brain grows, so make fewer, fuller calls. About 15 is the size that has been tried; a larger batch may run a small brain's server out of memory. A slow write can come back with a gateway timeout, an HTTP 502 or 504, or `outcome-unknown` while the brain goes on and saves it. When any write answers that way, read back what is there before you send it again: `history --limit 20` shows the newest changes first. A batch is saved whole or not at all, so look for one new entry of it.

## Check your work

Run the first two before you build as well, and compare. Run checks one at a time, as you do every command.

1. `./tapestry rules check-wire`: `tight` should be true.
2. `./tapestry --all-pages graph list-misfits`: names every node whose fields don't fit. On each page of the answer, `misfits` is the count so far, and the entries are under `elements`, with any that couldn't be judged. With `--concept 'stem#401413'` it finds each claim that still lacks its source.
3. `describe-node --node <key>` and `list-relationships --node <key>`: read back a sample against the source, never every entry.
4. Doubles: `./tapestry --all-pages graph list-elements --concept <key> --limit 200` gives every name in a concept. Sort them and look at those that repeat or nearly do. For one thing under two names, `search --q <words> --concept <key>`. In `list-elements`, `--concept` takes a kind's key; for a set, a superset included, give its key to `--set` instead. A set's key in `--concept` is refused with `not-a-concept`.
5. Things with no source: `./tapestry --all-pages graph walk --from <source> --types IS_RECORDED_FROM --direction in --limit 200` gives every thing recorded from a source. If the answer's `complete` is false, the walk stopped early: page `list-relationships --node <source> --type IS_RECORDED_FROM --direction in --limit 200` instead. A thing that `list-elements` gives and no source reaches has none. Periods, quantities, lexicon entries and claims never have that link.

Before you say a link isn't there, read the node's own links with `list-relationships --node <key>`. `graph walk` shows each node once, by one path, so when two nodes are joined by two links it shows only one of them.

## Reading to answer

1. `search --q <words>`, and read the names and passages it answers.
2. `walk --from <key> --from <key>`, up to 100 keys, for what is linked to the entries you found. For how one entry connects, `list-relationships --node <key> --limit 200` gives all its links, a page at a time.
3. The search in "Reading every claim about an entry" for the claims that name it.
4. `describe-node --node <key> --view lean` for the few entries your answer rests on. It reads one entry a call, so reading all you found this way is slow. `lookup-nodes --nodes <key> --nodes <key>` gives the names of up to 100 keys, not their fields.

If you trim answers with a script, don't guess their shape. `list-relationships` answers:

```
{ "success": true, "data": {
    "node": {…}, "type": null, "direction": "both", "pov": {…},
    "kept": 1, "leftOut": 0, "tagsLeftOut": 0,
    "relationships": [
      { "type": "IS_DONE_BY", "direction": "out", "from": "local#1", "to": "local#2",
        "node": { "tapestryKey": "local#2", "name": "…", "address": null, "author": null, "own": true },
        "properties": {} } ],
    "cursor": null } }
```

`data.node` is the entry you asked about. The `node` inside a link is the entry at its other end. A `cursor` that isn't null means there is another page. With `./tapestry --all-pages`, `data` is a list of these, one a page. The list is called `matches` in `search`, `nodes` in `walk` and `lookup-nodes`, and `elements` in `list-elements`.

## If you have the connector and not the command

It can always read. Writing is off unless its owner turned it on. On a person's own machine, phase 1 has `create-element`, `add-relationship`, `create-concept` and `create-set`. Phase 2 adds `update-node`, `add-to-concept`, `add-property` and `update-property`. It has no other write. So it can't link supersets, enumerate, change a concept's name or description, move an element, take something out of a concept, delete, take out a link or run a batch. It can make a concept but can't put it under a kind, since that takes `link-set`. Every new concept goes under a kind, so none the connector makes is finished: leave its instances until the command has linked it. In phase 1 it can't finish a claim either, so don't start one. When you need what it lacks, stop, say what is missing, and leave that part for the command. Don't put the fact somewhere else to get around it.

## Never

- Change, rename, delete or move a node that came with the firmware or with Stem. Stem's nodes aren't locked, so nothing will stop you. Your own links to them are fine.
- Go around a refusal, by `tolerate`, another route or another name.
- Make up a link type where Stem has one.
