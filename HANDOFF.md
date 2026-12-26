# Handoff: Little Science Game

Repo: https://github.com/superadalagi/little-science-game
Play test: https://kala-game-play.pages.dev/?v=12
Engine: Godot 4.8, GDScript, GL Compatibility, landscape 1280x720.

Mission 1 Water Cycle only. Bahasa Indonesia default, English option. No voice.
Name entry: native keyboard text field prefilled KALA, never on-screen alphabet.
Story, experiment, blackboard explanation every mission. Emotions varied, never scary.
No em dashes in UI or docs.

Owner playtest verdict 26 Dec 2026: broke, many bugs. Specifics not yet listed.
First job: hostile full playthrough every stage, phone landscape and tablet,
double taps, wrong answers, rotate portrait mid-game, reload mid-game,
language switch, empty and long name. Fix reproduced bugs, screenshot each stage.

QA gate:
1. godot --headless --path . --import, zero SCRIPT ERROR
2. godot --headless --path . -- --kala-test, expect KALA_TEST_PASS
3. Screenshots per stage landscape, layout assertions OK
4. Web export, check sizes

Web hosting note: Cloudflare Pages 25 MiB file limit. Working route is
uncompressed wasm split into two parts, loader concatenates in browser.
Gzip wasm stalls Android in-app browser. Do not use gzip route.

Audio WAV files are binary and missing from repo snapshot, generated locally.
All art procedural in scripts/world.gd. Main logic scripts/main.gd.
