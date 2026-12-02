<!-- mph:project cooking-channel -->
# Project settings: cooking-channel (example)

> A content project: a small YouTube channel with 5-minute recipe videos. Made up; no real channel.

## About
- Weekly recipe videos, shot from above (hands and pan only), voice-over. Shorts cut from each video.

## Language
- Language: English

## Modules
- knowledge: on
- profile: on
- suggestions: on
- obsidian: off

## Paths

| What | Where |
|---|---|
| Code | `..` <!-- here: scripts, footage and edit projects --> |
| Resume note | `RESUME.md` |
| Backlog | `BACKLOG.md` |
| Decisions | `DECISIONS.md` |

## Check
- Healthy when: every clip named in `../scripts/*.md` exists in `../footage/` (content check: no tests in this project).

## Knowledge map
- Channel research (other channels, titles, thumbnails) → `knowledge/channels.md`

## Media
- In git: small (over 5 MB → .gitignore) <!-- raw footage and renders stay out of git; scripts, thumbnails and small clips go in -->

## Commit / backup
- Push: `no`
