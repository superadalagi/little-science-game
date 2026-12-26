# Kala Godot project notes

Engine: Godot 4.8 stable, GDScript, GL Compatibility renderer.
Landscape 1280x720 isometric high-angle presentation like BabyBus (Mawski approved 26 Dec 2026), stretch canvas_items, aspect expand. Ground fills frame, no sky void, no bottom text card, prompt is a small top pill.

Hard rules:
- No voice. Music and sfx only, mutable.
- Language first, Bahasa default.
- Name saved once, never auto-return to name selection. Release blocker.
- Story, experiment, blackboard explanation every mission.
- Emotions varied, storm grumpy not scary, no scary villains.
- No em dashes in UI text or docs.
- Title is placeholder, revise later. Do not use the dropped working title.

QA gate before claiming playable:
1. godot --headless --path . --import, grep output for SCRIPT ERROR and ERROR.
2. godot --headless --path . -- --kala-test, expect KALA_TEST_PASS.
3. Screenshots per stage via xvfb-run godot --path . --resolution 1280x720 -- --kala-shot=<stage> --kala-shot-path=<png>
4. Web export, check export/web sizes.
