# Changelog

All notable changes to Leonida Patrol. Versions follow `MAJOR.MINOR.PATCH`.

Things marked *(experimental)* use game functions that are not fully verified
yet: if something misbehaves, please open an issue with your `vise.log`.

## Unreleased

### Patrol and dispatch
- Send marine patrol boats for water responses and check shoreline spawn points for water.
- Recover duty uniforms after damage, swimming or reload. Rebuild the selected pieces if the saved outfit has expired.
- Reserve civilian orders for D-pad Left or Alt+R so ordinary greetings and taunts keep their game controls.
- Talk to nearby officers on foot or in stopped patrols, request a scene briefing and give field orders. On-duty officers recognize a fellow officer on scene.
- Sergeant and higher ranks can receive supervisor requests, join the requesting officer on an investigation, take command or return the call to the unit.
- Restore backup visibility and opacity after spawning and fitting vehicle parts. Add backup markers, driven approaches and crew exits.
- Protect response crews from player damage. Keep them at the incident and clear the scene after more than 20 continuous seconds beyond 300 metres.
- Automatically send three patrol cars during on-duty attacks. Senior Officers receive five cars plus SWAT and a helicopter crew. Check ongoing combat on reload and avoid dispatching another group for each hit.
- Let tow trucks reach the vehicle from any side. Keep the load parallel to the truck and align the chassis heights.
- Senior Officers can search every compartment in one action. Interrupted searches leave the previous findings intact.
- Keep citations available until booking or transport, track issued offences across reloads and show which checks support a citation.
- Show the XP gap on the HUD and estimated interactions for promotion under Current shift in CAD.
- Tap L3 near the Hamlet PD gate to operate it on duty. Alt+O still works.
- Dispatch tow trucks from nearby clear roads without a 30-second wait or repeated attempts on the same blocked route.
- Clear weapons once when the duty loadout is ready.
- Separate patrol CAD records and investigations from the dispatch queue, unit board and radio log. Add a chart, clickable markers, agency seal and local zoom.
- Send assignments, acknowledgments, patrol orders and arrival updates over the radio. Keep a written log when a voice clip is unavailable.
- Drivers can stop and be contacted even when the road has no detected shoulder. A stationary driver no longer gets a second parking task.
- Align handcuffing, reserve two rear seats and keep the stopped car available for passenger contacts and evidence searches.
- Add move-along orders with a 20% refusal chance, solo patrol orders and delegated bookings. A 4% chance of a payoff on delegated pickup opens an investigation. Three corruption arrests earn a promotion.
- Add mobile CAD and station dispatch with separate ranks, a unit map, incident assignments, reports and National Guard support at supervisor rank.
- Keep patrol shortcuts and gameplay actions out of menu navigation. Release controls after the closing frame and fall back to game rendering if VISE rejects a frame.

### Citizen interactions
- Questions, tests and citations stay open until you go back. Done, Asked and Issued labels track progress for the current citizen. Back returns to the selected action. ID checks, plate checks and frisks keep the menu open.
- Locker, uniform and weapon menus remember the last selection during the session, including the part selected in each weapon slot.
- The same highlighted row now determines which action runs. The menu ignores the button held while opening it and skips unavailable actions.
- Use the D-pad or left stick and A/B, or the arrow keys and Enter/Backspace. The updated overlay also supports mouse clicks and right-click to go back.
- The full citation list includes Back. Long incident and cuffed-person menus scroll, with pages on the native fallback.
- Impound prompts stay out of the way while talking to a citizen.

### Locker room and stability
- Body armour and full restock refill protection without replacing your clothing. Use the uniform shop to change the visible vest. Buying armour at full protection costs nothing.
- The locker and uniform menus reuse unchanged frames and ignore held confirmation buttons when opening a new panel.
- Uniform changes wait for a complete outfit before replacing the current one. Install the new leonida_outfit.asi plugin alongside the three existing plugins.
- Traffic orders now check for changed drivers and deleted vehicles. Old light and siren commands are cancelled when switching cars.

### Added
- **12 interactive calls** *(experimental)*: domestic disturbance, fight outside a bar, shoplifter held by staff, loud party, trespasser who refuses to leave, car break-in, robbery in progress, welfare check, missing person, hit and run with the victim waiting, road rage with the victim waiting, abandoned vehicle. Each call has a hidden truth (who did it, whether anyone is hurt, whether the person runs, fights or is innocent), people to talk to (witnesses, victims, a second party you can detain instead), evidence to check, and its own actions (separate them, order them to leave, bring a missing person back, call an ambulance, tow the car). At the end a case note says whether you got it right, with XP and reputation for it. Talk to the people with the game's TALK prompt or the stop key; the call's own rows are under "About the call" in the stop menu.
- **Call types page:** F4 > "Leonida Patrol: Call types" switches every kind of call on or off.
- **More variety in the old calls:** new dispatch updates during shoplifting, suspicious person, drug activity, trespassing, disturbance, gas drive-off and suspended license calls.
- **Search consent and probable cause:** Starting a search at the car first asks the driver. Guilty drivers often refuse. Without consent you need probable cause (a failed test, something found on the driver, a warrant, a stolen car, an admission, or an arrest). Searching anyway costs XP and reputation, and what you find does not hold in court. Switch: Settings, "Search needs consent or probable cause".
- **Field sobriety test** (car stops and stops on foot): walk and turn, one-leg stand and the eyes, scored in clues. A failed test is probable cause and backs a DUI charge in court. Switch: Settings, "Field sobriety test".
- **Inspect the vehicle:** a walk around the car finds broken lights, dark tint, bald tires and the like, cited as one "Equipment violation". Switch: Settings, "Inspect the vehicle".
- **Resisting arrest:** a guilty person who did not raise their hands may pull free at the cuffs and run. Catch them and arrest them again. Pointing your gun first makes them comply. Switch: Settings, "Suspects may resist arrest". *(experimental)*
- **Shift goals:** three small goals per shift (tickets, a lawful arrest, a warning, a pursuit, a solid case, clean stops), each worth a bonus. Switch: Settings, "Shift goals".
- **Impound vehicles:** in a traffic stop, once the driver is out, "Impound the vehicle" calls a tow truck that takes the car away. It is lawful with a reason you have checked: no valid license, no insurance, a stolen car, the driver arrested, evidence from a lawful search, or an unsafe car from the inspection. A lawful impound pays XP once the car is towed; without a reason it costs XP like an unlawful search. When no tow truck can come, dispatch says so, nothing is paid or charged, and you can impound again. The tow truck drives round the queue the stop causes (and is moved past it when it stays stuck), waits until the stop ends, parks in front of the car with its hazard lights on, lifts the front of the car on its arm and drives off with it. Trucks, buses and other vehicles too big for a tow truck cannot be impounded. On foot and on duty, an "IMPOUND" prompt appears over the car next to you: press it to impound any car (the car of a stop, a parked or abandoned car) with the same rules. When no tow truck is sent, the hint says why. A parked car can also be impounded: stand next to it and request a tow truck (Request backup). Dispatch runs the plate first. The court summary notes an impounded car. Switch: Settings, "Impound vehicles".
- **Arrest:** the person raises their hands while they wait for you to step up with the cuffs. *(experimental)*

### Changed
- **Dispatch** never sends the same kind of call twice in a row. Dangerous calls (gunman, robbery in progress, pursuits) are rarer for new officers and more common at higher ranks; the gunman and the robbery in progress only come from the rank of Officer on.
- **Traffic stop menu:** the breath, drug and field sobriety tests share one "Tests" row.
- **Patrol car shop:** with no patrol car and too little duty pay, the entry car is free.

### Fixed
- **Tow truck** came as a box truck that looked like a bus: it now gets the wrecker bed with the tow arm, and it stays hidden until that bed is on. A tow truck that stops close to the car (traffic, the stopped cars in the way) now starts its work there instead of giving up after two minutes.
- **Pulled-over cars stopped in the middle of the road:** the driver now drives on at least 15 m and parks at the right edge of the road, found from the road nodes, leaving room for your car behind it. Where there is no shoulder it stops right at the edge. A car stopped at a light or in a queue pulls over too, and a car that still ends up in its lane gets one more try.
- **Pulled-over cars stopped in the middle of the road:** the driver now drives on at least 15 m, slowly, and parks with its right wheels on the shoulder or against the kerb, out of the driving lane, leaving room for your car behind it. The road edge is found from the road nodes; where it cannot be found the car goes 5 m to the right. It makes one calm manoeuvre and stops early where it is when it would back up, makes no more progress, or gets close to another car. A car stopped at a light or in a queue pulls over too.
- **Prisoner transport drove on the wrong side of the road** and crashed into traffic: the van used the flee driving style, which may take the oncoming lane. It now drives with the rushed style the backup units use (goes around slow cars, stays on its own side), with lights and an audible siren so traffic makes way, a little slower (22 m/s, 12 m/s within 60 m), and stops at the right edge of the road next to the prisoner instead of driving up to them. A van that stands still is still moved to a nearer road point.
- **Prisoner pickup was rough:** the officer was pulled out of the van, the prisoner was put in the back at once and the van left. Now the van stands still first, the officer gets out through the door, walks to the prisoner, waits a moment, and walks back with the prisoner following. The prisoner gets in the back, and the officer gets in once the prisoner is seated. A step that hangs is forced only after 40 s. A prisoner in your car gets out through the door when you call transport.

### Changed
- **New voices for everyone, and almost everything is spoken now.** All voices are new, made with ElevenLabs:
  your officer (a different voice as Jason and as Lucia), dispatch, the five other units and your partner,
  and the people you stop. Text on screen from dispatch, the radio, your partner and the people you talk to
  is now also spoken; the text stays as a subtitle.
- **Conversations:** when you pick a question, your officer asks it out loud and the driver or person on foot
  answers in their own voice. People get one of several voices by their name (male or female), and their
  manner (nervous, annoyed, drunk, ...) is heard in their voice.
- **Radio sound:** a radio filter with a squelch click and static for dispatch and the units; people in front
  of you sound like they stand outside instead of in a studio. Shouted commands are louder.
- Most lines have two takes, so the same line does not always sound the same.

## 1.1.12 – 2026-12-20

Small hotfix. Lua only: no new plugin.

### Added
- **Uncuff:** take the handcuffs off again; the stop stays open.
- **Citations after an arrest:** you can write tickets while the person is cuffed.

## 1.1.11 – 2026-12-20

New plugin `leonida_ui.asi` and updated `leonida_rs.asi`: install with the launcher and restart the game once.

### Added
- **Sharper menus:** the backup menu, weapon store and weapon mods are drawn by the new plugin. Screenshots include them.
- **Search the car at the car:** driver seat, passenger seat, rear seats and trunk, each with a search animation. The driver has to be out.
- **Follow me / Wait here** for a stopped person, so you can move them to the side.
- **Rail tab** (Duke 556 and VF5) with other handguards; front grips need a rail.

### Changed
- A towed car no longer ends the stop: you can still deal with the suspect.
- The tow truck is a different truck and parks much closer.
- The talk range for stopped people is better suited to standing next to a car.

### Fixed
- Some weapon parts could be bought but were never mounted (rail handguard, second barrel). If a second barrel shows as not owned, buy it again.
- Short freeze when using the Hamlet PD gate remote.
- Text on the licence card ran past the edge.

## 1.1.10 – 2026-12-20

Small hotfix. New plugin: restart the game once after updating.

### Fixed
- **Missing pictures with frame generation:** the backup menu, weapon store, weapon mods and station icons showed empty boxes or no icon. The game now draws them itself. *(tested in the backup menu)*
- **Secure the lane:** the unit gets more time to drive to the spot, and a car that did not move is told again sooner.

## 1.1.9 – 2026-12-20

Small hotfix. Lua only: no new plugin. Restart the game once after updating.

### Added
- **Highway Patrol uniform** in the uniform shop (tan shirt, campaign hat, patches), male characters only for now. Thanks to the player who reported it. *(not tested yet)*

### Changed
- **Station names:** Southwind National Coast Guard, Watson Bay Police Department and Mariana County Sheriff's Department use their own names instead of a nearby one. *(not tested yet)*

### Fixed
- **Light bar** on the Stanier, Bison, Landstalker, Buffalo and Gauntlet from the patrol car shop stayed dark. Buy or fetch the car again.
- **Light bar went dark on Shift** on some cars; the pattern is now set again. *(not tested yet)*

### Known issues
- A chosen paint colour may not show on some shop cars.

## 1.1.8 – 2026-12-19

Patrol car prices and ranks, and the SMG rank, are tuned. Lua values only: no new plugin.

### Changed
- **Patrol car prices and ranks:** Stanier $275 (Cadet), Lowline $500 (Officer I), Montagne $750 (Officer II), Buffalo $1250 and Landstalker $1250 (Senior Officer), Bison $1500 (Corporal), Gauntlet $3000 (Lieutenant), Coquette $5000 (Captain). *(not tested yet)*
- **SMG** needs the rank Senior Officer. *(not tested yet)*

## 1.1.7 – 2026-12-19

Restart the game once after installing: both plugins changed.

### Added
- **9 ranks** instead of 6: Cadet (0 XP), Officer I (250), Officer II (500), Officer III (750), Senior Officer (1250), Corporal (2500), Sergeant (3750), Lieutenant (5000), Captain (8000). Your XP is kept, so your rank may read differently than before. *(not tested yet)*
- **4 more built-in stations**, each with its own patrol car shop: Coast Guard Southwind, Watson Bay Police Department, Mariana County Sheriff's Office and Hamlet Police Department. *(not tested yet)*
- **6 more patrol cars** in the car shop: Stanier, Bison, Landstalker, Buffalo, Gauntlet and Coquette. They get a roof light bar, paint and police livery (the Coquette is set up like the game's "Enforcer Coquette").
- **Livery choice** in the car shop: step through all liveries of a car with a live preview, and turn the camera around the car (A / D or right stick). *(not tested yet)*
- **Hamlet PD gate remote:** on duty near the gate, press **Alt+O** to open or close it.
- **Uniforms of all departments** in the uniform shop: police, sheriff, coast guard and tactical units, including masks, vests and gloves where the unit has them. *(not tested yet)*
- **New random event, "Officer in distress" (11-99):** a panic alarm, a shouted radio call and a shoot-out with a gang. *(experimental, not tested yet)*
- **New call: wrong-way driver.** *(not tested yet)*

### Changed
- **New car order in the shop:** Stanier, Lowline, Montagne, Buffalo, Landstalker, Bison, Gauntlet, Coquette.
- **New car requirements:** Stanier $500 (Cadet), Lowline $500 (Officer I), Montagne $300 (Officer II), Buffalo $1200 and Landstalker $1000 (Senior Officer), Bison $800 (Corporal), Gauntlet $2000 (Lieutenant), Coquette $3000 (Captain). *(not tested yet)*
- **New weapon prices and ranks:** pistol $75, taser $50, shotgun $350 (Officer II), SMG $500 (Senior Officer), rifle $1250 (Lieutenant). Holo sights and the long scope need a matching higher rank. *(not tested yet)*
- **Unjustified deadly force** now costs 1250 XP instead of 500.
- **Alt only drives the siren:** it no longer switches the light bar, and the siren starts only while the lights are on. *(not tested yet)*

### Fixed
- An invisible leftover car could block the shop's car spot. *(not tested yet)*
- The new patrol cars have a siren sound. *(not tested yet)*

## 1.1.6 – 2026-12-19

### Changed
- **The mod now needs a second plugin, `leonida_rs.asi`.** The launcher installs it; restart the game once. Teleport, partner handling, traffic making room, car parts, backup driving, locker room and radio voice run in it.
- **Backup** starts behind you on your own road, based on the way you just drove, and pulls up closer to you.
- **Backup officers** can no longer be taken along as your partner.
- **"Secure the lane":** the unit parks behind your car, a little out into the lane.
- **Pursuit units** drive off once the suspect is in handcuffs.
- **Command prompt** is back as the game's own group at the bottom right.
- **Prisoner transport** is always white.
- **Tow truck** has a fixed truck body instead of a random one.
- The launcher installs the newest VISE release every time you install the mod (VISE 0.8.0 or newer). Without a connection it uses the VISE 0.8.0 it carries.

### Improved
- Fewer frame drops near suspects and during traffic stops.
- The car showroom brings your patrol car in a few seconds instead of about 20.
- You can talk to a suspect as soon as you lower your weapon.
- "Secure the lane" gets a stuck unit to the scene sooner.

### Fixed
- The light bar stays on after you leave the car, without a hidden driver.
- Handcuffs sit on the wrists behind the back instead of in front of the body.
- The command line stays visible while a document card is open.

## 1.1.5 – 2026-12-18

Hotfix on top of 1.1.4.

### Fixed
- **HUD gone after calling prisoner transport, a tow truck or an ambulance** (bug in 1.1.4): the mod stopped running, so you could no longer talk to anyone or pull anyone over.
- **Stutter after an arrest:** when the game refuses the handcuffs object, the mod now gives up after a few seconds instead of retrying every 2 seconds. In that case the suspect wears no visible handcuffs.
- **Stop menu:** the selection no longer jumps back to the first entry after each action.

### Changed
- The measurement log for testers now shows which part of the mod takes time.

## 1.1.4 – 2026-12-18

Hotfix on top of 1.1.3 (tag `v1.1.3`).

### Changed
- **Starting money is $750** (was $500). Only for a new save; an existing save keeps its money.

### Added
- **Measurement log for testers** (no effect on gameplay): the mod writes timing and list sizes to
  `logs\leonida_patrol_measure.log` in your game folder, next to `plugins\`. It needs the new
  `leonida_native.asi` (0.4.23) and a restart of the game. Please send this file when we ask for it.

## 1.1.3 – 2026-12-18

Compared with 1.1.2 (tag `v1.1.2`). Status tags: *(experimental)* uses game functions that are not fully verified; *(not tested yet)* was built and checked offline but not yet played through in the game.

### Added
- **Armory (locker room):** buy each weapon once and keep it. No more duty kits. Pick your duty loadout (one sidearm, the taser at $75, one long gun, one melee weapon: knife or baton). It is saved and handed out at the start of every shift. *(experimental)*
- **Armory, fullscreen store:** a card and a picture for every weapon.
- **Armory, modify view:** Space / X on your pistol opens a close look. The weapon floats in front of your officer, and you can mount attachments. Duke 556 works in-game; shotgun and VF5 are not checked yet. *(experimental)*
- **Prisoner transport:** after an arrest the stop menu has **Call prisoner transport**. A van arrives, an officer takes the prisoner to it and drives off. *(experimental)*
- **Backup menu:** hold D-pad Up on duty (Alt+B or F4) and pick a unit from pictures at the bottom of the screen. Driving stays yours while it is open. *(experimental)*
- **Backup, situation-aware:** send two units after a fleeing car, or have a unit park behind the car you stopped. Up to three units at once. Roadblocks are not available yet. *(experimental)*
- **Suspect personalities:** coward, hothead, gambler, cold pro, drunk, loudmouth, runaway, stubborn, maniac or clever. They change how a driver flees and when they give up. *(experimental)*
- **Own map symbols:** stations, suspects, calls, prisoners, your partner, backup, radar hits, the showroom and your parked car. *(experimental)*
- **Suspect marker:** it shrinks with distance and sits above the car. A target off screen shows as a dot at the screen edge with the distance. *(experimental)*
- **Dispatch:** a new female voice for dispatch and the other units, with a clearer radio sound, much louder than before. *(not tested yet)*
- **Dispatch calls:** every call has three written wordings.
- **Launcher:** new **Check for updates** button. The launcher downloads the mod files of its version from this repository on first install (internet needed), checks every file, and skips files it already has. *(GitHub download not tested yet)*
- **Body armour:** buying it in the locker room also gives you the game's Body Armor vest on the item wheel. Needs VISE 0.7 or newer. *(experimental)*

### Changed
- **Backup units** come from around the chase, often ahead of the suspect, and join as it reaches them. A patrol car already nearby takes the call before a new one is sent. Units keep a 40 m minimum spacing from each other and from parked cars. A unit left behind catches up and drives behind you. A unit that does not show up is tried a second time. *(experimental)*
- **Tow truck** starts 40 to 90 m away and no longer deletes a car that drove off. *(not tested yet)*
- **Suspects on foot** run instead of walk, and become a vehicle chase if they take a car. They spawn at street level, not on shop roofs. *(experimental)*
- **Getaway drivers** drive like the game's own: slightly slower, no swerving off the road, and a new escape order only when the car is really stuck. *(experimental)*
- **Arrests:** the driver is pulled out of the car, an arrest animation plays, and the person is handcuffed. The weapon is put away first. *(experimental)*
- **Hands up** when you pull someone over, and they stay up while you aim. *(experimental)*
- **Traffic stops:** the car pulls over to the side. Cars make way for your patrol car and lights, one after another.
- **Story missions pause while you are on duty.** Do not go on duty in the middle of a story mission. *(experimental)*
- **Button hints** follow the device you last used: keyboard keys on keyboard, controller buttons on controller, the patrol car shop included. *(experimental)*
- **Locker room, armory, uniform shop:** walking, shooting and the weapon wheel are blocked while they are open.
- **Uniform:** you keep your own clothes at the start of a shift. Pick your uniform in the uniform shop.
- **Pursuit:** switching on the lights no longer makes the game stutter.
- **Patrol car shop:** the car's parts are read over several frames, so the short freeze while browsing and buying is gone. *(experimental)*
- **Launcher:** smaller.

### Fixed
- Removing people and cars no longer keeps asking the game about them afterwards, which could crash it.
- **VISE 0.8.0:** officers can be spawned again (uniform shop, backup, suspects, hidden driver) when VISE refuses. Confirmed in-game.
- Backup units no longer arrive as plain vans or riot vans instead of patrol cars.
- Backup no longer appears right beside or inside your car. It starts on the road behind you.
- A backup car with its lights on and a dark light bar gets the full police set of parts. *(not tested yet)*
- "Officer not found" during pursuit backup: the officer is created before it is moved. *(not tested yet)*
- Backup units no longer spawn into occupied spots, and the stutter when their engine starts is gone. *(not tested yet)*
- Map blips of partner, backup and tow truck follow their unit. Going off duty clears the event blip and the patrol car marker, so no blips are left behind. *(not tested yet)*
- Arrest: the weapon is put away before the suspect gives up. Confirmed in-game.
- Arrest: the person is turned 0.5 s before the clip so the animation lines up. *(not tested yet)*
- Weapon attachments mount correctly (by slot ID). Confirmed in-game for Duke 556.
- The floating weapon in the modify view keeps a fixed pose. *(not tested yet)*
- Modify view: reused weapons are visible again, the sky background is gone and the HUD is scaled to 80 %. *(not tested yet)*
- Taser: handed straight into your inventory. The game had refused it to the player through the script, so a hidden NPC copy was removed. *(not tested yet)*
- Officers who should drive a car now do so reliably. *(confirmed in log)*
- Body armour holds while the vest is worn. Confirmed in-game (vital 150/150).

### Known issues
- The first aid kit does not reach the player yet, and its effect (adrenaline, painkillers) is not checked.
- Backup car: the light bar sometimes stays dark while the siren works. Cause still open.
- Roadblocks are not in yet (the game native is waiting for approval).
- Arrest: the grip on the suspect is not finished.
- Modify view: shotgun and VF5 not checked in-game; red dot and compensator never seen in-game.
- Taser for Jason and Lucia not yet confirmed in-game (the officer's taser works).
- Not in yet: screams and laughs as sound, donuts, fences, staggering on foot.

## 1.1.2 – 2026-12-14

- Launcher: the new "Start as Series S" switch (1.1.1) sat behind the buttons and could not be seen. It now has its own
  row under START GAME.

## 1.1.1 – 2026-12-14

- **Launcher: new "Start as Series S" switch on the Play page (LarpCity).** Until now the launcher always started the game
  as a Series X, which is very slow on weaker PCs. Switch it on and START GAME starts it as a Series S (same as
  `series-s.cmd`). The choice is remembered.

## 1.1.0 – 2026-12-14

- The launcher is now a full window with pages: Play, Settings, Controls, Help & log.
- Settings page: switch the HUD, calls, voices, radio chatter and more on or off without opening the game.
- Controls page: pick your own keyboard keys for every action (controller buttons stay as they are).

- **The launcher (now called Leonida Patrol Launcher, `LeonidaPatrolLauncher.exe`) sets up everything:** it also finds LarpCity and VODKA folders, installs VISE 0.5.2 for you when it is
  missing or too old, and sets `tick_hz = 144` so the on-screen display no longer flickers on VODKA.
- **SHOW vise.log** button in the launcher: opens the log file for bug reports.
- **VODKA:** icons and markers now follow the real window size (they sat in the wrong place), and the car shop offers
  both patrol cars on a fresh install.
- **Bicycles are no longer suspects**, and random traffic events are milder and rarer (a driver slows down when you switch
  on your lights).
- **Pull over moved from Alt+E to Alt+R**, because E also gets you out of the car.
- **Emergency lights on the keyboard:** **Q** switches the light bar on and off, **Shift+Q** (a short tap) steps through
  five light patterns. The siren sound is the game's own **G** key. Alt+L and Alt+K are gone. *(experimental)*

## 1.0.0 – 2026-12-12

The first full release: a new interface from top to bottom, a weapon store, a patrol car
shop, your own face in uniform, a short introduction and many fixes.

### Added
- **Introduction for new players:** five small tasks above the map walk you through
  your first shift and tick off while you play. You can start or stop it in the F4
  menu *(not tested yet)*.
- **Controls overview:** every button on one screen, in the locker room and in the F4
  menu. It shows controller or keyboard, whichever you use *(not tested yet)*.
- **Patrol car shop** *(experimental)*: buy a patrol car and change its light
  bar, livery, push bar, cage and paint. Park your own patrol car near the shop
  to change that one.
- **Your own head in uniform** *(experimental)*: on duty you wear the full police
  uniform and keep your own face, hair and beard. The first time an officer has to
  be nearby; after that the uniform is remembered.
- The installer now also installs the small plugin `leonida_native.asi`, which the
  uniform and the weapon store need. Restart the game after installing.
- **Save my position** (F4, Places): writes down where you stand and which way
  you look.
- **Weapon store** *(experimental)* in the locker room: five duty kits by rank, from the
  sidearm kit ($100) to the full kit with shotgun and SMG ($900). Rows stay grey until
  you have the rank. Your weapons are taken away again when you go off duty. The small
  plugin `leonida_native.asi` hands them out.
- **Teleport to station** (F4): jump to any of your stations from anywhere.
- **New call "Gunman: shots fired":** the driver stops, pulls a pistol and shoots. Shooting
  an armed suspect in that fight is justified and does not get you suspended.
- **Armed drivers fire for real** *(experimental)* when the plugin is installed; without
  it they fight with fists.

### Changed
- **New look:** the duty display, the call and the radar are now one patrol
  computer at the top right. Messages are cards at the bottom, short notices sit
  above the map *(not tested yet)*.
- **Locker room, weapon store and shift report** have their own screens instead of
  a plain list and a line of text *(not tested yet)*.
- Distances are shown in feet and miles.
- **F4 menu tidied up:** four pages (duty, settings, places, XP and money) with
  short names. Test entries are hidden until you turn on **Show test menus** in
  the settings.

### Fixed
- Alt+K switched the siren and also saved your look as the uniform. It only does the
  siren now; saving the look is in the F4 settings.
- The F4 menu showed "On duty: OFF" while you were on duty.
- Cars from the patrol car shop: the engine is started for you, which the light
  bar needs, and the shop no longer leaves out or mixes up the roof bar
  *(not tested yet)*.
- Menu clicks were lost after a cold start ("works on the third try"). The first
  click counts now.
- Teleport and the F4 pages worked only while on duty. They work any time now.
- Your partner could pull you out of your own car and then stood around. He rides along
  as a proper group member now *(not tested yet)*.
- Officers no longer attack you when you get into a patrol car, and the police ignore
  you while you are on duty *(not tested yet)*.
- The dispatch message showed only a cut-off red "DISPATC" chip, and the radar covered
  the top of the document card. Both fixed.
- A crash on the loading screen that could happen after an update is gone.
- Animals are no longer picked as suspects on foot.

### Known limits
- **No taser.** The game refuses to hand the Coil Shocker to the player on every route we
  could find (the same happens in vise-menu), so the kits have a pistol, knife, shotgun and
  SMG only. A script taser is planned for a later version.

## 0.9.1 – 2026-12-11

### Changed
- **Radar redesigned:** metal housing, seven-segment displays with unlit ghost
  segments and a soft glow, a lamp that lights when a target is locked, a red
  lamp that blinks for a fast target, and the tag shown as a small plate.
- Accident scenes: the cars stand further apart so trucks no longer clip into
  the other car.

## 0.9.0 – 2026-12-11

### Added
- **Patrol radar** (top right, on duty in a car): dual radar with your speed, the
  speed of the car right ahead and its tag, in mph. A target over 60 mph shows red
  in the FAST window.
- **Random traffic events:** every minute or two a car near you runs red lights,
  speeds or weaves through traffic. A yellow marker follows it; pull it over for a
  justified stop (+XP, the right offence on the ticket).
- **Personalities:** drivers and people on foot answer differently (polite,
  annoyed, panicked, cocky, tired, chatty, drunk). Honest people repeat their story,
  liars change it.
- **People run:** a shoplifter or other guilty person on foot can bolt. They show
  warning signs first (nervous, looking around) and flee when the stress gets too
  high; catch them within 3 m or lose them.
- **Armed drivers** *(experimental)*: some get out after the stop and fight with
  fists or run. No shots are fired.
- **Gun pointed at someone:** they get scared and may raise their hands. A command
  button (X, Alt+G) shouts "Show me your hands", "Step out of the vehicle" and "Don't move".
- **Every call in the test list:** F4 page "test every call".
- New officer voice clips for the commands and the accident call.

### Changed
- People now leave a car through the door instead of teleporting out.
- Fleeing drivers push harder through traffic.
- Accident scenes: cars stand closer together and drivers walk out.
- The patrol car from the locker room is placed lower (no more floating).
- The stop key works again at buses and trucks.

## 0.8.0 – 2026-12-11

### Added
- **Reputation** (0–100, shown as REP in the HUD): clean arrests, backed
  tickets, polite stops and won pursuits raise it; wrongful arrests, contested
  tickets, letting criminals go, lost court cases and use of force lower it.
  High reputation brings more serious calls. Low reputation keeps you on minor
  calls, Internal Affairs warns you, and below 10 you are suspended.
- **Evidence in court:** when a prisoner is booked, every charge needs its
  proof: breath test for DUI, ID check for a warrant, plate check for a stolen
  car, search or frisk for drugs. Nothing proven means the case is dismissed
  (−40 XP), everything proven earns a bonus.
- **Shift report** when you go off duty: time, arrests, tickets, warnings,
  pursuits, court cases, mistakes, XP, pay and reputation change.
- **GPS route to calls:** a call across the map sets a waypoint, so the
  minimap shows the route line. It is cleared when you arrive or the call ends
  (a waypoint you set yourself in the meantime stays).
- **XP and money page** in the F4 menu ("Leonida Patrol: XP and money"): give
  or take 100 / 1000 XP and $100 / $1000, or reset either to zero.
- **Refuel patrol cars** ($25): the game's pumps do not take police cars, so at
  a gas station your patrol car shows a REFUEL prompt when you stand next to it.
- **Backup** *(experimental)* (Alt+B or F4): a patrol unit drives to you with
  lights on, joins a pursuit, and clears when the call is done.
- **Your partner works with you:** runs the plate at a stop, gets out and
  covers the car, and talks on the radio during a pursuit.
- **Radio traffic:** other units and dispatch talk now and then; F4 page
  "Leonida Patrol: radio" sends 10-4, Code 4, 10-8 or asks for your status
  (Code 4 also sends backup home).
- **Locker room: Repair patrol car** ($100): fixes the patrol car you drove
  last (within 60 m), otherwise the nearest police car.

### Added
- **More kinds of calls:** armed robbery suspect, road rage, street racing, gas station drive-off
  (by car), and a man with a gun, drug activity and trespassing (on foot). Some come with a
  dispatch update that the suspect is armed; a frisk or search can find the weapon.

- **Launcher window:** `LeonidaPatrolInstaller.exe` (from the release page) installs, updates and removes the mod,
  finds your VISE folder by itself and can start the game.
- **Partner combat test** *(experimental)*: F4 entry "Experiment: partner engages the suspect (5 s)" sends your
  partner at the suspect for five seconds. Never automatic; suspects still do not shoot.

### Changed
- **New logo** ("Neon Leonida Patrol Skyline") in the README, the launcher window and the program icon.
- **Ask for ID goes over the radio:** you call the check in (10-29), dispatch answers by voice
  with random wording: clear, active warrant, or invalid license. The warrant no longer
  shows on the license card.
- **Radio chatter is spoken** by other units and dispatch, not only shown as text.
- **Emergency lights in stages:** one button (Alt+K / RB + D-pad Down) steps through
  lights only, lights and siren, and off. L3 keeps the game's behaviour.

### Fixed
- Stops are more reliable: stopped drivers stay put, fleeing drivers keep fleeing, and released cars drive on again.
- During a stop the driver-check message lost letters (too much drawn at once); the text is shorter now.
- Dogs are no longer picked as suspects on foot.
- Map markers from older mod versions stayed in the world after an update;
  they are now removed when the mod loads.
- Animals (birds on roofs and the like) are no longer picked as suspects on foot.
- Suspects on foot are now found at the reported place, not wherever you
  happen to arrive from.

## 0.7.0 – 2026-12-11

### Added
- **Calls on foot:** shoplifting, public intoxication, disturbance and
  suspicious person. The suspect is a pedestrian marked in red; walk up and
  they stop for you. Ask for ID, ask questions, breathalyzer, frisk, then ticket,
  arrest or let them go. Some wave you off the first time.
- **New tickets on foot:** public intoxication, disorderly conduct, petty theft,
  drug paraphernalia, loitering.
- **Calls change on the way:** dispatch passes on new reports while you look
  for the suspect ("the stolen car was used in a robbery", "the driver looked
  drunk"), and the suspect's record or behaviour changes with them.
- **Dispatch follows the suspect car** while you look for it: heading, area and
  speed every 15 s.
- **Time of day matters:** drunk drivers and public intoxication mostly at
  night, shoplifting mostly by day.
- Calls happen at fitting places: shoplifting at shops and gas stations, drunk
  people at bars.
- Test calls for the new calls on foot.
- **Light bar stays on when you get out alone** *(experimental)*: a hidden
  officer keeps the driver seat warm and leaves when you walk back to the car.
- **Locker room:** on duty the station door says LOCKER ROOM and opens a menu:
  body armour, first aid kit, ammo, full restock, a patrol car, or go off duty.
  You pay with **duty pay**, earned with every XP (shown in the HUD; you start
  with $500). Mistakes cost money too. The patrol car is the nearest parked
  police car, marked on the map, or a new one brought around behind you
  *(experimental)*. Weapons can't be handed out by a script: use vise-menu
  loadouts.

### Changed
- The free "Restock at the station" is now the locker room (going on duty
  still gives you a full kit for free).

### Fixed
- The "can't aim" symbol on people on duty: the "everyone ignores you" setting
  from 0.5.0 is off again (officers are kept calm another way).

## 0.6.0 – 2026-12-11

### Added
- **Your work survives mod updates.** A running traffic stop, your prisoners,
  your patrol partner and the call you are driving to are kept when the script
  reloads (a new version is installed while the game runs).
- **Test calls** (F4 → *Leonida Patrol: test calls*): start a call right away
  with a chosen suspect: runs at once, floors it at the stop, ignores you until
  the siren, cooperative, pursuit, wanted fugitive, or a call across the map.
- **Four new calls:** reckless driver, hit and run, suspended license, expired
  registration.
- Calls now come up with different frequency (traffic violations most often,
  pursuits least).

### Changed
- Dispatch calls are now plain data in `scripts/lib/leonida_patrol_calls.luau`:
  new calls can be added there without touching the code.
- Losing a rank now says **Demotion** instead of "Promotion".

### Fixed
- A call without its own radio clip no longer switches the dispatch voice off
  for the rest of the session.

## 0.5.0 – 2026-12-11

### Added
- **Calls across the map:** dispatch sends you to a real place (shop, gas
  station, bar, bank) 300 m – 1.5 km away. A yellow marker shows the way on the
  map and on screen; the suspect is found when you get there.
- **Suspects behave differently:** some run as soon as they see your lights,
  some pull over and then floor it when you walk up, some ignore you until the
  siren is on, most comply.
- **Dispatch updates during a chase:** heading, area and speed every 15 s.
- **Use of force:** shooting a suspect or prisoner without cause brings
  Internal Affairs, −500 XP and a 5-minute suspension from duty. A fleeing
  suspect with a warrant is only reviewed (−100 XP).
- Officers near you no longer react to your drawn gun while you are on duty
  *(experimental)*.

### Fixed
- Suspects can be targeted again (the "can't aim" symbol on suspects).
- Pursuits no longer end after 3 seconds when the fleeing car is slow to start.
- Talking to drivers of tall trucks: the car's distance counts too, and a stuck
  talk menu is reset by the stop key.

## 0.4.0 – 2026-12-11

### Added
- **Patrol partner** *(experimental)*: walk up to an officer, talk (TALK
  prompt or D-pad Left) and ask them to ride with you. They follow you, get in
  your car, wait on command and can be dismissed.
- **New HUD "call first":** the active call as headline, status chips (ON DUTY,
  PURSUIT, CALL WAITING), the next step with controller buttons, messages in the
  lower third that fade in and out.
- **Prisoners** stay in the car and are walked to the station door when you
  arrive *(experimental)*.
- The light bar can stay on while you are out of the car if your partner takes
  the wheel *(experimental)*.

### Changed
- The mod is split into several files under `scripts/lib/`
  (`leonida_patrol_*.luau`); the installer copies them.
- The stop key (D-pad Left / Alt+E) opens the talk menu within 6 m of a stopped
  driver, also for tall trucks.

## 0.3.0 – 2026-12-11

### Added
- **Dispatch voice:** calls are read out over the radio with the area, and
  dispatch asks for a free unit (F4 toggle *Dispatch voice*).
- **Officer radio:** your officer answers with Florida Highway Patrol codes
  (10-8, 10-7, 10-51, 10-50 with area and tag, 10-31, 10-15, 10-98).
- **Traffic stops:** generated plates, license status, priors, warrants,
  registration, insurance and blood alcohol. Run the plate, ask questions,
  breathalyzer, frisk. Ten citation offences with fines; XP rewards checks that
  back the decision.
- **Document cards:** the driver's license (or ID card) and the vehicle
  registration appear top right during a stop.
- **Light bar and siren:** L3 once = lights only, twice = lights and siren, like
  the game's own button.
- **Order out of the vehicle:** the driver stays out and gets back in when
  released.
- **Installer:** `Install.cmd` finds any VISE install, copies the mod and sets
  `vise.ini`.

### Changed
- The uniform survives script reloads and comes off on a new game.

## 0.2.0

- Station icons, map markers named after the nearest impound, callouts,
  pursuits, prisoners and transport, XP and ranks, uniform on duty, duty kit.
