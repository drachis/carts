# Witchcap code notes

Reference for an AI working on this cart: what the code does and what to
keep when changing it. The cart's Lua has no comments (PICO-8 caps a cart
at 65535 characters as well as 8192 tokens, and comments cost characters),
so everything a comment would say is in `notes/`, one file per module.
Read only the file for the module you are changing.

| Notes | Module |
|---|---|
| [notes/data.md](notes/data.md) | tuning string, parse_record, per-level lists |
| [notes/effects.md](notes/effects.md) | sparks, bursts, dance beat, flights to the pot, the trip's ripples, silhouette |
| [notes/forest.md](notes/forest.md) | level generation, the cylinder map, backdrop trees, moon, bats, ground ripple, mushrooms |
| [notes/hut.md](notes/hut.md) | the walking hut: gait, legs (shared with potions), roof, chimney, smoke, lantern |
| [notes/main.md](notes/main.md) | modes, runs, music selection, HUD, end screens, draw order, cartdata layout |
| [notes/potion.md](notes/potion.md) | recipe, picking, poison doses, delivery |
| [notes/title.md](notes/title.md) | title scene, text, logo, cabinet doors and paging input |
| [notes/victory.md](notes/victory.md) | potion colour and kind, draw_potion, victory screen, ribbon, cabinet |
| [notes/witch.md](notes/witch.md) | movement, broom, poison effects on her, sitting, drawing |

**Format.** Each note is headed

    **module.lua:N** `start of line N`

The quoted code is what the note is about; N is where it was last seen.
The body is short facts about that code. A **Keep:** line is a constraint
for future changes: behaviour the user asked for or tuned, or something a
test or another module relies on. Notes are in line order.

**Using them.** Before changing a function, open its module's notes file
and read the notes around it (grep for the function name in a quote).
Many record behaviour the user tuned over several rounds (the hut's gait
above all), which the code alone does not show. Notes in one file can
point at another module (shared helpers, layering); follow those.

**Keeping them right.** Change a note in the same commit as its code.
`py notes_lines.py` checks that every heading's quote is still on its line;
`py notes_lines.py --fix` moves headings whose code only moved; a quote
found nowhere means the code changed, and the note and its quote need
rewriting by hand. A new note's heading is given its quote by
`py notes_lines.py --anchor`. A new module gets a new `notes/<module>.md`
and a row above. `py run_tests.py` fails if a note is stale, sits in the
wrong module's file, or a comment is back in the Lua.
