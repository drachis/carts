# PICO-8 workflow retros

Cross-project retros of *how* the PICO-8 games get made. Each project's own
retro (proj/bal8tro/RETRO.md, proj/witchcap/RETRO.md) covers that game; this
file covers the process and the action items it produced.

# 1st workflow retro: dustroom to crestbeat (2026-10-15 to 2026-11-19)

**Sprint scope.** Four projects after the bal8tro retro: dustroom, loretta,
dragonroom, crestbeat (with its smooth and synth branches). About 165
commits. Team: the user (product owner, playtester, art direction) and
Claude (implementation, tests, release). Evidence: the user's 428
messages in the session transcripts, every commit, and the test tooling in
each project compared with the skills.

## Outcome

| Project | Goal | Delivered | Pitch to live page |
|---|---|---|---|
| dustroom | movement test bed | room, replay, dust cleaning; 2375 tokens | not released (test bed) |
| loretta | charming corgi platformer | 8189 tokens, itch.io | ~29h wall clock, 2 sittings |
| dragonroom | dragon character test scene | grew into a small game; 8170 tokens, itch.io | ~28h, 2 sittings |
| crestbeat | Godzilla-VR-paced mech shooter | 8170 tokens, itch.io | ~8.5h, 1 sitting |

Three of four shipped, each at 99.7% of the cart limit. Lead time fell
project by project, mostly because tooling and parts carried over.

## Flow

- **Batch size:** one playtest note, one commit (about 40 commits a
  sitting). Kept the product playable at every commit and made notes
  cheap to reverse.
- **Feedback loop:** the user watched tests run and played a copy between
  prompts. The suite went from 97s to 8s in crestbeat; after that it ran
  on every step.
- **Rework:** loretta's art took four rounds to match the reference
  picture; its squirrel mechanic changed shape about nine times (stomp to
  chase to climbing two-ball rig). dragonroom's pounce took three. Most
  of the squirrel churn was discovery the user drove and is healthy; the
  art rounds were waste (see Stop).
- **Escaped defects** (found by the user, not the tests): a cart 9
  tokens over the limit, a commit message claiming a change that wasn't
  in it, stale screenshots presented as current, and a tool reported
  missing that was installed.

## Keep

- Pitch and DESIGN.md first, smallest playable next.
- One note, one commit, token count in every message.
- Measure before tuning (motion logs, bots, recorded "golden" runs before
  any refactor).
- Reusing proven parts across projects (the hut's legs became a corgi's
  trot and a dragon's gait; one game's payout panel became another's).
- Levels designed as plans the tests play (crestbeat), so difficulty notes
  were about feel, not broken levels.
- A test suite fast enough that nobody skips it.

## Stop

- Committing before the full test run passes. The rule existed and was
  broken three times in one loretta sitting.
- Splitting test carts only after one overflows (every project).
- Drawing a character from memory of a reference picture.
- Reporting something missing without searching for it.
- Leaving fixes in one project's copy of a shared script, or in memory,
  instead of the shared skill.

## Start

- Runner checks the real cart's budget, not just the test carts'.
- Plan test-cart budgets when the game passes ~6000 tokens.
- Measure reference art at game scale and preview beside it before code.
- End each project with a short process check: anything fixed locally
  that the shared tooling should get?

## Action items

| Action | Owner | Status | Done when |
|---|---|---|---|
| run_tests.py fails if the real cart is over 8192 | Claude | done (skills 2702c86) | tested on a crestbeat copy: passes real, fails padded |
| Commit-gate, test-budget, reference-art, tool-search rules in skills | Claude | done (2702c86) | next project has no escaped defect of these kinds |
| level-plans skill from crestbeat/loretta | Claude | done (2702c86) | used on the next game with designed difficulty |
| Slim dragonroom's golden recorder | Claude | open | before dragonroom's next compaction |
| dustroom feel notes | user | open, optional | if dustroom is picked up again |
| Behaviour scenarios (Gherkin to test carts) | user decision | deferred ("Not now", 2026-11-04) | revisit only if playtest notes get lost or misread between sessions; no defect this sprint needed it |

## Not verified

Sound in all four carts (Claude cannot hear it); dustroom has not been
playtested.
