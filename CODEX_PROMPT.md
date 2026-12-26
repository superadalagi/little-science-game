# Codex Prompt: Design Kids Science Game From Scratch

You are lead game designer and technical architect. Design this game from scratch.
Existing repo https://github.com/superadalagi/little-science-game is a failed
prototype reference only. Read HANDOFF.md, AGENTS.md, README.md, scripts/main.gd,
scripts/world.gd to learn what was tried and what broke. Do not inherit its
architecture, layout, or quality bar. Keep only the proven lessons.

## Player
- Boy, 4 years old, quite smart. Reads long sentences very well, counts to 100,
  simple adding. Asks why about everything: volcanoes, tornadoes, countries on
  maps, thunder and lightning.
- Favorite games: BabyBus, Khan Academy Kids.
- Phone and tablet, landscape. Sessions 1 minute and 3 minutes.
- Parent goal, verbatim: "I want to make games about science. To explain
  everything and also space." Not fun only. Real science, explained simply.

## Locked decisions, do not reopen
- Space plus Earth science, 10 missions. Mission 1: Water Cycle.
  Others: Day and Night, Moon Shapes, Eight Planets, Gravity,
  Thunder and Lightning, Volcano, Tornado, Map and Countries (Indonesia first),
  Rocket to Space.
- Core loop: why question, guess, child causes the phenomenon himself,
  cause and effect, short explanation with real science words, sticker or badge
  naming the discovery, next mission unlocks. No recall quiz at end.
- No hero character. Objects and phenomena are the focus. Buddy avatar mix:
  astronaut animals, planets, robots, rockets, vehicles.
- Tap plus choose actions. Easy, but child must pick the right picture.
  After 2 wrong guesses, show right answer with explanation.
- Bahasa Indonesia default, English option, language selection first.
- No voice at all. Music and sound effects only, mutable.
- Name entry: native keyboard text field, never on-screen alphabet.
  Name and avatar saved once, never return to name selection during play.
- Solar system map plus sticker book. Badges, stickers, unlocks.
- No scary villains. Emotions varied, storm can be grumpy, never scary.
- No parent mode. Screen only, no real-world missions.
- Story and explanation required every mission. Blackboard style recap worked.
- Title is not decided. Propose names, do not use a child name in the title.
- No em dashes in UI, docs, or your replies. Plain wording, simple sentences.

## Quality bar, why previous build failed
Parent playtest verdicts: mechanics too 2D, no story, no explanation, buggy,
images collide, name screen trap, web loading stuck, many bugs still.
Reference: BabyBus 3D games, Baby Panda Discovery Games and Little Panda
Policeman gameplay. Isometric high angle, ground fills frame, textured place,
full-body characters in world, camera pans per beat, tiny corner UI,
one big object per screen, huge touch targets, almost no text walls.
Design must read 3D on a phone screenshot, not flat cards on a background.

## Your job, in order. Do not build yet.
1. Research first. Find skills, repos, templates, asset packs we can clone or
   reuse legally: Godot 4 kids game templates, 3D low-poly nature and space
   assets, UI kits, animation and juice libraries, sound packs.
   For each: link, license, stars or last update, what we take, what we skip.
   Verify links exist. No invented repos.
2. Engine decision with evidence: Godot vs Three.js web vs other.
   Score: BabyBus-close 3D feel, Android performance, web loading size and
   speed on mid Android phone, build and deploy simplicity, asset pipeline.
   Previous Godot web wasm was 31 MB and loading was painful. Solve this.
3. Game design document: core loop, 10 missions table (why question, child
   action, science explained, counting or reading moment, reward),
   progression, sticker book, map, session length, difficulty ramp.
4. Mission 1 full design: beat by beat storyboard, every screen, exact
   Bahasa and English copy, interactions, animations, sounds, fail states,
   what the child learns and how we know it worked.
5. Art direction: 3 style options with references, color palette, typography,
   character and environment approach, how we get BabyBus finish without a
   studio. Recommend one, with trade-offs.
6. Technical plan: architecture, scene structure, state machine, save system,
   localization, audio, performance budget, asset list with sources,
   web hosting plan that loads fast on Android, Android APK plan,
   testing plan including real device and child solo test criteria.
7. UX flow map: first run, returning run, every tap from open to badge.
   No dead ends, no traps, every button tested. Name entry in under 10 seconds.
8. Risks and honest limits: what will still look worse than BabyBus and why,
   what could break, what you cannot verify without a real device.
9. Build order: prototype scope for Mission 1 only, milestones, what parent
   approves at each gate before you continue.
10. Full product plan, not only missions:
    - Roadmap: prototype, Mission 1 to 10, seasons, new topics after space
      and Earth, update cadence, version plan for 12 months.
    - Content pipeline: how one mission goes from idea to shipped, science
      fact checking source list, copy writing Bahasa and English, art, audio,
      test, release. Time and cost estimate per mission.
    - Distribution: web link, Android APK, Play Store, iOS later, offline play,
      install size budget, update method without app store.
    - Audience and growth: who else plays this, Indonesian parents first,
      channels, shareable moments, no ads to kids, monetization options
      ranked with parent trust impact, free vs paid decision.
    - Safety and privacy: kids data rules, no accounts, no tracking by default,
      COPPA and Indonesian rules basics, parent gate for external links.
    - Accessibility: reading level, color blindness, motor skills, sound off
      play, big targets, one hand play.
    - Quality system: device test matrix, child solo test protocol, bug
      severity rules, crash reporting without tracking kids, release checklist.
    - Budget and team: tools, asset packs, paid services, monthly cost,
      what one parent plus AI agents can do, where human help is needed.
    - Success metrics: finish rate, replay, child can explain the science,
      session length, parent verdict. How we measure without analytics on kids.
    - Risks: platform, cost, content accuracy, scope creep, abandonment plan
      so the game still works if development stops.
11. Questions for parent: only questions that change the design, numbered,
    with your recommended answer for each so parent can reply by number.

## Output format
- Plain wording. Short sentences. Tables where they help.
- Every claim about a repo, asset, or benchmark needs a link.
- Separate facts, your opinion, and guesses. Label guesses.
- End with: your single recommended direction, and the first approval you need.
- Do not write code in this round. Plan first, build after parent approval.
