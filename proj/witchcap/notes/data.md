# data.lua notes

Notes on data.lua, one per heading: the quoted code, short facts, and a **Keep:** line where a change must respect something. Format and upkeep: ../CODE_NOTES.md.

**data.lua:1** `function parse_record(text,separator,into)`

Parses `key=value` lines into a table (or `_ENV`, for globals). All tuning lives in the string below it. Speeds are pixels per frame at 60fps.
Keep: tuning as data in this string, not as Lua assignments; it is the cheapest form in tokens. Witch and hut starting tables use parse_record too.

**data.lua:53** `level_wanted,level_imposters,level_par=split(level_wanted),s`

Per-level lists for 9 levels: mushrooms wanted, imposters grown (other forms of wanted families), par in seconds. The rest of the 22 mushrooms are from unused families. All levels share level_seconds (60).
Keep: pars at about 2x the tests/pace.lua bot's on-foot time (5 17 21 27 29 29 29 29 29s), tighter on levels 7-9, which differ only in par. gen_cart.py reads level_wanted to precompute each level's potions.
