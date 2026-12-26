# Kala science game plan, 25 Dec 2026

Working title: Why, Kala? / Kenapa, Kala?
Reason: Kala asks why about everything he sees. Every mission starts with one of his real why questions.

## Locked direction
- Space plus Earth science, 10 missions.
- Kala is 4, reads long sentences very well, counts to 100, simple adding. Real science words, no dumbing down.
- Tap plus choose, easy right-picture guesses, no recall quiz at the end.
- After 2 wrong guesses, show the right answer with explanation.
- Both plays: 1-minute Quick Wonder and 3-minute full Mission.
- Bahasa plus English on screen, voice toggle Bahasa or English, music plus sounds.
- Phone plus tablet, portrait first, landscape works too.
- He taps letters to spell his name, chooses an avatar from a mix: astronaut animals, planets, robots, rockets and vehicles.
- Solar system map plus sticker book. Badges and unlocks.
- No hero character carrying the game, objects and phenomena are the stars. Avatar is his identity on the map.
- No scary villains, no parent mode, screen only, no ads, no login, no chat.
- Visual style picked 25 Dec 2026: Style B calm flat storybook. Warm cream background, soft flat shapes, muted coral, teal, mustard and navy, lots of whitespace, Khan calm. Sample: style-samples/media-generation-portrait-phone-game-screen-des-0-8ac19285-6525-4246-b861-e8116be75fdf.webp. Tweak picks 25 Dec 2026: 4B generic nature, 6B calm but more playful and funny. Style B v2 samples: map style-samples/media-generation-use-the-first-image-as-exact-a-0-ed23a8c6-a757-48be-a6e5-7857d78c04ae.webp, Mission 1 style-samples/media-generation-use-the-first-image-as-exact-a-0-44be4ec6-da61-4366-bdb8-f78271611201.webp. Unanswered tweak questions kept at sample defaults.

## Core loop, every mission
1. Why question, readable sentence plus voice. Example: Why does rain fall from clouds?
2. Guess: choose 1 of 3 big pictures.
3. Do: Kala causes the phenomenon. Drag, tap, spin, squeeze, build, sort.
4. See: cause and effect animation he triggered.
5. Explain: 1 to 2 real sentences, science word in Bahasa and English.
6. Next step, 3 to 4 steps per mission.
7. Finish: sticker and badge naming what he discovered, next mission unlocks. No end quiz.

Quick Wonder mode: steps 1, 3, 5, 7 in about 1 minute.
Mission mode: all steps plus a deeper Why More card, about 3 minutes.
Replay: new guess pictures, deeper fact card, counting and adding woven in, up to 100.

## Screens
1. Start: tap letters for name, choose avatar, language and sound icons. This solves the voice toggle with no parent mode: two big icons on the start and map screens.
2. Map: Earth island in the center for Earth missions, orbit path around it for space missions. Locked missions are grey planets or clouds with a lock. His avatar stands on the current mission.
3. Mission: one phenomenon, big action area, progress dots, voice replay button, word card.
4. Sticker book: every badge, tap a sticker to hear its fact again.
5. Celebration: badge flies into the book, unlock animation, play again or map.

Progress saves on the device first. Account and sync are technical decisions for later.

## The 10 missions
1. Water Cycle remake, first build. Why does rain come back?
2. Day and Night. Why does the Sun disappear? Spin Earth.
3. Moon Shapes. Why does the Moon change shape?
4. Eight Planets. Which planet is biggest, reddest, ringed? Order, size, color, counting.
5. Gravity. Why do things fall? Drop, jump on Earth, jump on the Moon.
6. Thunder and Lightning. Why do we see lightning before we hear thunder? Count the seconds.
7. Volcano. Why does a volcano erupt? Pressure builds, lava flows, safe distance.
8. Tornado. Why does air spin? Warm air, cold air, spinning funnel.
9. Map and Countries. Which country is this? Indonesia first, then continents and neighbors.
10. Rocket to Space. Why does a rocket need so much fire? Countdown, fuel, orbit, floating.

## Mission 1 in detail: Water Cycle remake
Goal: fix the old slideshow by making Kala cause every stage.
1. Guess: Where does rain come from? Cloud, ocean, mountain pictures.
2. Evaporation / Penguapan: drag the Sun over the ocean, tap rising vapor droplets, count them. Sun heat turns ocean water into vapor.
3. Condensation / Kondensasi: drag cold air to the vapor, droplets join and build a cloud. Choose which droplets join.
4. Precipitation / Presipitasi: squeeze and tap the heavy cloud, rain falls, count raindrops into puddles, simple adding.
5. Collection / Pengumpulan: guide the river from mountain to ocean by tapping the path. Water returns, cycle starts again.
6. Finish: Rain Maker badge, cloud sticker, Day and Night unlocks.
Words learned: evaporation, condensation, precipitation, collection, vapor, droplet, cycle, plus Bahasa pairs.
Old version problems fixed: Sun on screen, Kala causes each stage, voice plus readable sentences, progress dots, reward, definite ending, portrait first.

## Difficulty for a smart 4-year-old
- Sentences are real and readable, voice reads along with word highlighting.
- Science words are not hidden: evaporation, gravity, orbit, pressure.
- Numbers to 100 and simple adding appear inside actions, never as a separate test.
- Why More card after each mission for deeper facts when he wants them.
- Wrong guesses are safe. First wrong: gentle hint. Second wrong: right answer shown with explanation, game moves on.

## Sound and voice
- Gentle music loop, cause-and-effect sounds: rain, thunder far away, rocket rumble, pop, splash.
- Voice toggle Bahasa or English on start and map screens. Mute icon always visible.
- Voice source is an open decision: recorded, generated, or device speech. Quality matters, no robot voice if it sounds bad.

## Build order
1. Prototype Mission 1 only, with name, avatar, map shell, sticker book shell.
2. Test with Kala. Watch: does he guess, act, and explain back in his own words? Does he replay?
3. Fix from the test, then build Missions 2 to 5.
4. Build Missions 6 to 10.
5. Polish: voice, music, animations, deeper fact cards.
6. Technical discussion before public release: GitHub repo, hosting, domain, save data, updates. Parked until Mawski says go.

## Success test
- Kala finishes a mission alone in 1 to 3 minutes.
- He can say the why back in his own words.
- He asks to play again or asks a new why question.
- No adult reading or explaining needed.

## Parked questions for later
- Final title and name.
- Voice source and quality.
- Art route: drawn shapes, generated images, or simple 3D.
- Technical: GitHub, hosting, domain, save sync across phone and tablet.

## Build approval 25 Dec 2026
- Mawski approved Style B v2 and said go for interactive Mission 1.
- Emotion rule, his words: emotion does not need to be all happy. Storm could be angry and sorts. Apply varied emotions: sun cheerful, cloud giggly then heavy/tired, storm grumpy/angry but not scary, moon sleepy, volcano proud/excited, tornado dizzy, etc. No scary villains.
- Prototype scope: start screen tap letters for name plus avatar mix, world map shell with 10 missions (Mission 1 playable, others locked preview), Mission 1 Water Cycle full loop, sticker book shell, badge/unlock celebration, language toggle Bahasa/English, sound toggle, progress saved.

## Overseer reports 25 Dec 2026
- Logic: PASS overall. Science EN/Bahasa accurate, guess and 2-wrong reveal, counting 8, adding 4+3, toggles, save tested. Bug: precipitation cloud clipped left, counter overlaps puddle.
- Design: PASS with fixes. Genuinely Style B v2, emotion variety pass. Fails: guess answers cut off, evaporation empty, precipitation cloud clipped, river crude blue bar, emoji chrome, Play below fold, sticker fact below fold.
- Gameplay: FAIL for solo Kala test, PASS completable prototype. About 41 taps, 3 to 5 min, verbs are tap counters, Next below fold, guess spoiled by raining scene, vapor does not visibly rise, cold air invisible, cloud pre-exists, rain falls during adding, Mission 2 unlocked but not playable, audio may be silent (AudioContext never resumed).
- Fix round ordered: fit one phone viewport with sticky Play/Next, unclip cloud, resume audio on first tap, physical verbs (vapor rises from ocean, visible cold, no cloud until droplets join, press-hold squeeze, drag/trace river), unspoil guess, stop rain during adding and hide printed numbers until answered, honest Mission 2 coming soon wording, shorter one-sentence explanations protected from tap-cancel, replace emoji chrome with SVG, redraw river wavy, fill evaporation scene, bigger map nodes, buddy avatar inside mission scenes.
- Title revision parked at Mawski word 25 Dec 2026: Why, Kala? was Muse working title, never approved. Game just needs a proper name put on it. Revise later, after fix round. Do not rename yet.
