# dragonroom code notes

Reference for an AI working on this cart: what the code does and what to
keep when changing it. The cart's Lua has no comments (PICO-8 caps a cart
at 65535 characters as well as 8192 tokens, and comments cost characters),
so everything a comment would say is in `notes/`, one file per module.
Read only the file for the module you are changing.

| Notes | Module |
|---|---|
| [notes/data.md](notes/data.md) | tuning, colours, breaths, wing shape |
| [notes/view.md](notes/view.md) | camera, projection, the plane, ground marks |
| [notes/dragon.md](notes/dragon.md) | movement, spine, stepping, leg IK, head and mouth |
| [notes/body.md](notes/body.md) | drawing the dragon: sorted parts, tubes, legs, wings, head, palette swap |
| [notes/breath.md](notes/breath.md) | breath puffs, ground marks, their drawing |
| [notes/blocks.md](notes/blocks.md) | block buildings: wood and stone, burning, knocking, falling, breaking, drawing |
| [notes/swarm.md](notes/swarm.md) | the swarm: marching, mobbing, flying, burning, crushing, the dragon's health, drawing |
| [notes/sheep.md](notes/sheep.md) | the sheep: grazing, bolting, being eaten to heal |
| [notes/main.md](notes/main.md) | picker, play and replay, input, HUD |

**Format.** Each note is headed

    **module.lua:N** `start of line N`

The quoted code is what the note is about; N is where it was last seen.
The body is short facts about that code. A **Keep:** line is a constraint
for future changes: behaviour the user asked for or tuned, or something a
test or another module relies on. Notes are in line order.

**Using them.** Before changing a function, open its module's notes file
and read the notes around it (grep for the function name in a quote).
Notes in one file can point at another module; follow those.

**Keeping them right.** Change a note in the same commit as its code.
`py notes_lines.py` checks that every heading's quote is still on its line;
`py notes_lines.py --fix` moves headings whose code only moved; a quote
found nowhere means the code changed, and the note and its quote need
rewriting by hand. A new note's heading is given its quote by
`py notes_lines.py --anchor`. A new module gets a new `notes/<module>.md`
and a row above. `py run_tests.py --no-comments` fails if a note is stale,
sits in the wrong module's file, or a comment is back in the Lua.
