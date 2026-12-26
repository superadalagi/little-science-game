# QA notes for overseers

Project: ~/workspace/kala-game/godot
Engine: ~/workspace/tools/godot/godot (4.8.stable.official)
Web export: export/web/index.html (serve folder over http, not file://)
Screenshots: screenshots/*.png portrait 720x1280, screenshots/tablet/* 1024x768 and 1280x800

Test commands:
- Simulated playthrough: godot --headless --path . -- --kala-test
  Expect KALA_TEST_PASS. Uses isolated user://kala_test_save.cfg.
- Stage screenshot: xvfb-run godot --path . --resolution 720x1280 -- --kala-shot=<stage> --kala-shot-path=<png>
  Stages: lang name avatar story sun count cold squeeze payoff add river board badge stickers map

Hard rules to verify:
- No voice anywhere. Music and sfx only, mute top right.
- Language first, Bahasa default, ID/EN toggle in play.
- Name saved once, relaunch skips name selection. Release blocker.
- Story, experiment, blackboard explanation.
- Hold actions require touch near object, big button fallback.
- Emotions varied, storm grumpy not scary.

Overseer fixes incorporated:
- Gameplay: reframe, adding drops moved clear, hold near object, vapor gathers into cloud, mountain payoff, one-sentence prompts, stronger faces.
- Logic: real sticker book, double-tap guards, future river markers visible with wiggle, language toggle in play, isolated test save.
- Design: solid overlays no ghost bleed, camera beats, 3D avatar buddies, river ribbon, blackboard diagram cards with cycle arrows, world map over diorama, tablet screenshots.

Known limits:
- Procedural primitive characters, not BabyBus studio art.
- Web wasm about 31 MB. Hosting and Android export not done, Mawski decision.
- Audio generated synth WAV, not recorded.
- Title placeholder, revise later.

Fix round 2 (overseer retest: logic PASS fixes, gameplay FAIL solo, design FAIL):
- River: pale channel plus bright blue ribbon mountain to sea, all 4 gold markers with white rings visible, Tetes rides above ribbon, avatar aside.
- Framing: safe margins every stage, prompt card opaque and smaller, progress bar moved to top, no ghost bleed, characters clear of UI.
- Story hero Tetes big center; payoff Tetes lands big on mountain slope with splash, confetti, prompt delayed 0.55s.
- Map is an opaque illustrated world: winding path, island missions, locked grey with Segera hadir, avatar marker, sticker book entry from map. Tablet board and map centered.
- Badge celebration: cast on stage, confetti, big medallion, cloud sticker flies to sticker button. Sticker tiles are colored art cards, fact line inside overlay, tap earned sticker shows fact.
- Squeeze pill fixed to Presipitasi. Cold beat: frost sparkles, wind rings, vapor gathers into a faint forming cloud that grows, touch must start near vapor or wind, fallback button appears after 2 failed taps.
- Language toggle refreshes buttons and lang, name, avatar, board, badge, map, stickers screens. Overlay double-tap guard on all screen buttons. Screenshot QA uses isolated user://kala_shot_save.cfg.
- Avatar buddies distinct: astronaut glass helmet and backpack, boxy robot, planet with ring and continents, rocket with window face, fins and flame, standing on a stage platform.
- Evidence: 15 phone screenshots 720x1280, 12 tablet screenshots (story, squeeze, board, map, badge, river at 1024x768 and 1280x800), KALA_TEST_PASS with stickers stage and language toggle assertions.

## Isometric landscape rebuild, 26 Dec 2026
Mawski approved rebuild isometric landscape like BabyBus. Reference frames viewed: babybus-study discovery and policeman contact sheets.
- Landscape 1280x720, high-angle camera, grass terrain with patches, path, houses, trees, rocks, flowers, fence, sea with shore, saturated river channel mountain to sea, snow mountain, soft shadows.
- Characters full body in world, Tetes arms and feet, buddy bounce and sway, faces tilted to camera, solid mouth, grumpy cloud kept.
- UI minimal: prompt top pill, science word chip, corner ID and mute, action button bottom right, no bottom text card.
- Language, name, avatar, board 4 cards in row, badge cast, gold sticker, map islands over isometric terrain with avatar and Tetes foreground.
- QA: import clean, KALA_TEST_PASS, 15 landscape screenshots in screenshots/landscape, contact sheet screenshots/landscape-contact.jpg, 12 tablet landscape screenshots in screenshots/tablet-landscape (1280x800 and 1024x768).
- Honest limit: procedural primitive characters and terrain, not BabyBus studio models or textures. Structure and camera now match BabyBus presentation, art finish does not.

## Isometric blocker fix, 26 Dec 2026
- Root cause overlay collapse: title label autowrap plus shrink-center collapsed to one character wide, pushing lang/name/stickers controls offscreen. Fixed min width 820, autowrap off, solid pill titles on lang/name/avatar/board/badge/stickers/map, fact pill, cycle pill.
- Layout assertion: layout_problems() checks overlay buttons and labels onscreen and not collapsed. Runs in test harness for lang/name/avatar/stickers/map/board and prints KALA_LAYOUT per screenshot. Synthetic vapor tap through handle_tap in test.
- Camera pulled back, sun/cloud/wind/avatar positions moved inside safe margins phone and tablet.
- Name Hapus and OK side by side, OK solid disabled style, visible over river.
- Map 5 islands per row, full labels, path dots through world, avatar visible at Mission 1, locks and Segera hadir. Sticker tiles 182 wide, right column fits.
- River sandy banks both sides, shoreline foam, grass tufts, 4 gold markers visible in river shot. Prompt, action, science chip shrunk. Confetti moved behind faces, cold avatar clear of tree, cloud clear of ID button.
- Evidence: KALA_LAYOUT OK all 15 landscape 1280x720, tablet 1024x768 and 1280x800 for lang/name/story/squeeze/river/board/badge/stickers/map, contact sheets screenshots/landscape-contact.jpg and screenshots/tablet-contact.jpg inspected.

## Polish fix round 26 Dec 2026
Map winding island path with sandy shores, avatar at Mission 1, full labels. Sticker art cards colored with white borders, smaller tiles. River Tetes big above ribbon. Sun and cloud moved clear of prompt pill. Name slots on solid white pill, characters hidden behind keyboard removed, dim wash dropped. Cold wind streaks and frost, vapor rising diagonal, cloud off roof. Board copy shortened, no word breaks. Tablet 4:3 camera pulls back for safe margins. Sea gradient bands and wave crests. Count vapor rises from sea. Layout OK all landscape and tablet shots, test pass, web re-exported. Not hosted, Mawski tests next.

## Bug hunt fix round, 26 Dec 2026
Mawski: web build broke, many bugs. Hostile playthrough phone 915x412 web headless Chromium plus native stage shots phone/tablet/portrait.
Root cause class: touch and mouse emulation both on, _unhandled_input handled both, every tap processed twice (count jumps, river skips, cold drag doubled). Fixed: emulate_touch_from_mouse off, only mouse events handled, release anywhere clears hold, focus loss clears hold, cold drag completion clears hold, world hold validity rechecked.
Other fixes: splash/confetti one-shot and stopped on replay/board/map/stickers; nearest-target count/river taps, current river marker bigger, future marker wiggle visible; tweens killed and async timers token-guarded on replay; name field empty with KALA placeholder (typing no longer appends to KALA), select-all on focus, typed name preserved on language toggle, Ganti nama has Batal and returns to map/stickers without forced avatar repick or restart, empty rename keeps old name; avatar title widened, buttons aligned to projected previews with spacing-based width, previews tappable; portrait rotate prompt scaled; mute button text Suara/Diam instead of tofu glyph, risky glyphs replaced with numbers/words; music starts on first gesture; add wrong double-tap guard; language toggle preserves add hint, river done, sticker fact, badge no re-celebration; resize rebuilds avatar/map/badge; save name stripped, avatar clamped, save errors warned.
Evidence: screenshots/bughunt/phone2 (before, count stuck 7 in script taps, sun release outside), phone-fixed (after, lang to stickers to rename), edge (English, empty name, 12-char name), fixed-tablet, fixed-portrait.
QA: import 0 SCRIPT ERROR, KALA_TEST_PASS, layout OK checked stages, web export wasm 31 MB pck 238 KB, APK rebuilt about 27 MB.
Honest limits: tablet full click playthrough not done (native key stages only), web reload and rotate mid-game not reached in timed headless run (portrait native shot and harness name_skip cover parts), real Android keyboard and touch not tested here.
