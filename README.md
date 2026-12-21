<p align="center">
  <img src=".github/banner-skyline.jpg" alt="Leonida Patrol" width="100%">
</p>

**Leonida Patrol** makes you a patrol officer in GTA VI. You pick your own
stations, the radio crackles with calls, your officer answers in real Florida
Highway Patrol 10-codes, and every stop ends with a call you have to get right:
ticket, arrest or let them go. Get it wrong and it costs you.

|  |  |
| :--- | :--- |
| **Game** | GTA VI 1.0.2.1, PC |
| **Needs** | [VISE](https://github.com/letilav0/VISE) 0.8.0 or newer The launcher adds it if it is missing |
| **Version** | 1.1.12, see the [changelog](CHANGELOG.md) |
| **State** | 1.1.12. Some parts are still untested, see [Not played through yet](#not-played-through-yet) |
| **License** | Code GPL-3.0, ElevenLabs voices and CC BY-NC-SA 4.0 officer clips ([details](#credits)) |
| **Fluxer**  | https://fluxer.gg/EOMffVjq |
| **Discord** | https://discord.com/invite/xcCzTQHZQw
| **Buy me a Coffe** | https://buymeacoffee.com/zockernext |

## A shift in Leonida

1. **Clock in.** Drive to one of your stations and use the **GO ON DUTY** prompt.
   You keep your own clothes (change in the locker room's Uniform shop) and get full health, armour and a fresh
   magazine. Police cars around you unlock, and the cops leave you alone.
2. **Wait for the radio.** Every 45 to 110 seconds dispatch puts out a call:
   a traffic violation, a stolen car, a drunk driver, a wanted fugitive or a
   pursuit already running. Take it and your officer answers *"10-51, en route"*.
3. **Light them up.** Find the red marker and pull the car over, or stop any car
   in front of you on your own. Your officer reads the tag over the radio in
   NATO phonetics and dispatch comes back with what it found.
4. **Work the stop.** Walk up to the window and talk. Check the papers, ask
   questions, run a breath test, search the car. The license and the
   registration show up as cards on screen.
5. **Decide.** A ticket backed by something you actually checked pays well.
   Ticketing or cuffing someone who did nothing costs XP.
6. **Bring them in.** Some drivers floor it. Ram them or box them in. A cuffed
   suspect climbs into your back seat. At the station they get out and you walk
   them to the door to book them. Or call prisoner transport for less XP.

## Getting started

**Install this fork.** Close the game, download and extract [the main branch](https://github.com/Skila1/leonida-patrol/archive/refs/heads/main.zip), then merge both the `plugins` and `scripts` folders into your VISE runner directory. Keep your existing VISE libraries and saved data. On Windows with VISE installed, you can also run `.\installer\install.ps1 -Target "D:\Game"` from PowerShell, substituting the path to your runner. Restart the game after changing plugins.

**Body armour.** Locker purchases refill protection without changing your appearance. Use **Uniform shop → Vest** for a visible vest. **Reapply uniform** rebuilds your current selection for free if an older version left clothes missing.

**Launcher builds.** Use a launcher built from this fork for the changes below. The original author's launcher downloads the original mod.
On install it downloads the mod files of its version from this repository into that folder (internet needed the first
time; every file is checked, and files that are already there are not downloaded again). It does everything:
it looks for your game runner (LarpCity, VODKA) and VISE, **installs or updates VISE to its newest release**
(downloaded from the VISE repository and checked against its checksums; without a connection the VISE 0.8.0 inside the launcher is used), copies the mod into the `scripts` folder, installs four plugins,
`leonida_native.asi` (inventory), `leonida_outfit.asi` (uniform checks), `leonida_rs.asi` (backup, locker room, traffic, radio voice and more) and `leonida_ui.asi` (sharper menus; restart the game once) and sets three values in `vise.ini`:
`enable_overlay = true`, `max_source_bytes = 262144` and `tick_hz = 144` (VISE's default of 60 made the on-screen
display flicker on some runners). Your old `vise.ini` is kept as `vise.ini.leonida-backup`, and your saved progress is never touched.
If something does not work, press **SHOW vise.log** in the launcher and send that file with your report.

The launcher also has a **Settings** page (switch features on or off) and a **Controls** page where you pick your own keyboard keys. Close the game first, save, and the changes apply at the next game start. Controller buttons are fixed.

```
LeonidaPatrolLauncher.exe                      find VISE and install
LeonidaPatrolLauncher.exe -Target "D:\Game"    install into that folder
LeonidaPatrolLauncher.exe -Uninstall           remove the mod, keep your saved data
```

<details>
<summary>Installing by hand</summary>

Install VISE 0.8.0 or newer (`Install-VISE.cmd` from the VISE Runner Bundle), set the three `vise.ini` values above, then copy this repo's `scripts` and `plugins` folders next
to your runner `.exe`:

```
scripts\
├── leonida_patrol.luau      the script VISE loads
├── lib\
│   └── leonida_patrol_*.luau  parts of the mod (HUD, lights, partner, ...)
└── leonida_patrol\
    ├── police_station.png   station icons
    ├── sheriff_station.png
    └── voice\               radio clips (.opus)
```

Start the game and look for `leonida_patrol: loaded` in `vise.log`.
</details>

**Your first station.** Five are built in, each with a patrol car shop next to it: Key Lento Police Department, Southwind National Coast Guard, Watson Bay Police Department, Mariana County Sheriff's Department and Hamlet Police Department. For more,
drive to a police station or sheriff's office, open **F4** → **Extensions &
Custom Menus** → **Leonida Patrol: Places** and pick **Add police station here** or
**Add sheriff's department here**. Up to 32 stations are kept.

## First steps

Do this once, in this order:

1. **Go on duty.** Drive to the Key Lento Police Department (or a station you
   added) and use the **GO ON DUTY** prompt. You get health, armour
   and ammo, and $500 duty pay to start with.
2. **Open the locker room.** On duty, the same prompt at the station now reads
   **LOCKER ROOM**. It sells armour, a first aid kit and ammo, and holds the
   car options below.
3. **Buy a patrol car.** Police cars stay locked; yours comes from the patrol
   car shop next to the station (locker room → **Patrol car
   shop**). **LB / RB** switch the model, **A** buys it and opens its equipment:
   light bar, livery, push bar, cage and paint. **X** takes the car, **B** leaves.
   The first model in the list is the Stanier ($500); better models cost more and need a higher rank.
   To change the car you drive, park it near the shop and open the shop again.
4. **Bring the car to you.** Lost it or parked far away? Locker room →
   **Bring my car**. **Repair patrol car** costs $100.
5. **Get in and take a call.** Dispatch offers a call every minute or so:
   **D-pad Right** takes it. No call yet? Pull over any car in front of you
   with **D-pad Left**.
6. **Earn money.** Duty pay grows with your XP (about $1.50 per XP). Good
   stops, backed tickets and arrests pay; wrongful ones cost you. At a gas
   station your patrol car can be refilled for $25.

If the locker room or the shop is empty, make sure you are on duty. The mod
learns police models and their equipment from patrol cars it has seen, so give
it a moment near parked ones.

## Buttons

Keyboard keys shown are the defaults; change them in the launcher (Controls page).

| Controller | Keyboard | Does |
| :--- | :--- | :--- |
| LB + D-pad Down | Alt+P | Go on or off duty (at a station) |
| D-pad Right | Alt+Y | Take the call dispatch is offering |
| D-pad Left | Alt+R | Pull over the call's car, or the car in front of you |
| Hold D-pad Up | Alt+B | Request backup |
| LB + D-pad Left | Alt+X | End the current call |
| RB + D-pad Right | Alt+T | Call prisoner transport |
| RB + D-pad Left | Alt+D | Open CAD while in a vehicle |
| RB + D-pad Down | G (game key) | Siren: the game's own siren key |
| L3 in a police car (once / twice quickly) | – | The game's light bar button: lights only or off / lights and siren |
| RB + D-pad Up | Q | Light bar on / off; Shift+Q (tap) = next light pattern |
| X (while aiming a gun at someone) | Alt+G | Shout a command: hands up, step out, don't move |
| RB + D-pad Left, then F4 menu | Alt+H | Show or hide the HUD |
| Tap L3 (horn) in a vehicle | Alt+O | Open or close the Hamlet PD gate while on duty within 30 m. Outside that area L3 retains its lights controls. |

The HUD always shows the next step and the button for it, so you don't have to
learn this table.

## Officer orders and supervisor calls

On duty, press D-pad Left or Alt+R within 4.5 m of an officer on foot. For a stopped patrol car, get within 7 m and slow to a stop. Choose **What's going on?** to get a briefing without closing the menu. Ambient patrols can only report what the mod can observe.

Senior Officers can ask an available officer to step out, hold position, follow, watch a suspect or go on solo patrol. Temporary orders expire after a minute. An officer already assigned to an emergency or a backup call has a smaller set of options.

At Sergeant or above, a unit may request a supervisor for a shoplifting report, trespass, vehicle break-in or bar fight. Accept with D-pad Right, follow the route and meet the officer at the white marker. **Assist with the investigation** has the officer cover the subject. **Take over the call** lets you lead independently. **Have the unit handle it** leaves the case with the unit. If the officer cannot spawn, the radio gives you the briefing and the call proceeds.

## Automatic backup

While on duty, an NPC actively fighting you triggers a radio alert and an automatic response. This works outside traffic stops and during calls. Active combat is checked again when the script reloads. A continuing fight uses one response group.

| Patrol rank | Response |
| --- | --- |
| Below Senior Officer | Three patrol cars with officers |
| Senior Officer and above | Five patrol cars, an armored SWAT team in a Police Riot and a Police Maverick with a pilot and rifle gunner |

Patrol cars and the SWAT truck drive in from nearby clear spaces. Their crews get out to fight. Air support moves into a hover over the incident. Look for backup markers on the map. Terrain, streaming and engine limits can delay the ten-second response target. The log distinguishes spawning, deployment and visibility.

Responders are protected from the player’s group. When that setting is unavailable, they receive the same invulnerability as manual backup officers. You can leave them fighting at the original scene. They clear after you spend more than 20 consecutive seconds over 300 metres from that scene. Coming back within 300 metres resets the timer. Going off duty clears the response immediately. A vehicle you are using is released to the game instead of being deleted under you.

## Stops and custody

While on duty, press D-pad Left or Alt+R near a pedestrian to give a move-along order. A refusal gives grounds for arrest in the mod. The same button talks to a stopped driver. Drivers aim for the roadside and can stop in place when no parking point is available.

After an arrest, approach your squad car and select **Seat prisoner**. There are two rear custody seats. Walk back to the stopped car and use **Stopped vehicle** to contact passengers individually. Once the car is empty, approach each door or compartment to search. From Senior Officer onward, choose **Search entire vehicle** from any side. Consent and probable cause rules still apply. Stay within 160 m until finished. Towing ends access. A truck normally approaches from the side or behind you. The 5–10 second ETA depends on traffic and a clear approach. The truck can stop within 16 m on any side at road level. The towed car attaches level behind it.

## CAD and dispatch

Open **CAD terminal** at a station locker or press RB + D-pad Left in a vehicle. The patrol terminal shows your current shift, the nearest station, stops, prisoners, reports and Internal Affairs cases. Select the nearest station to set a route.

Use Left/Right for tabs, Up/Down for rows, A to act and B to go back. In Dispatch HQ, X sets a route and Y zooms. Keyboard equivalents are the arrows, Enter, Backspace, Space and F.

With the updated `leonida_ui.asi`, click a tab or row to select it. Click the highlighted row again or use the action button to confirm. Right-click goes back. In Dispatch HQ, click an incident marker to select the call. Click the map background to change scale. Restart the game after updating the plugin.

At **Senior Officer** (1,250 patrol XP with the shipped tuning), talk to a nearby officer to assign solo patrol. Calling transport assigns a junior officer when available. Missing intake records open an Internal Affairs case. Check GPS, review the camera, interview the officer and choose whether to authorize arrest. Every third corruption arrest advances one patrol rank, up to the limit.

Choose **Dispatch HQ** from a police or sheriff station locker while on duty and between calls. Assign available units to 911 calls, reports and anonymous tips. Select a unit on the **Unit board** to send it on patrol or recall it. Dispatch sends the order, the unit acknowledges it and reports arrival. The **Radio log** retains the latest 24 transmissions. Voice playback follows your radio settings and available clips. Completed incident reports go to patrol CAD. Assigned units can finish their work after you leave.

| Dispatch XP | Role | Units |
| --- | --- | --- |
| 0 | Call taker | 3 |
| 100 | Dispatcher | 5 |
| 300 | Senior dispatcher | 7 |
| 650 | Dispatch supervisor | 9 |

Bank robberies and terrorist attacks require two units. Supervisors can select National Guard support in place of one unit. One local lead is always required.

Dispatch simulates responders, incidents, Guard support and Internal Affairs decisions. The dispatch map plots world coordinates over an original illustrated chart. Streets and shorelines are approximate. Incident blips appear on the game map while the console is open. Following a dispatch waypoint takes you to the location without spawning a patrol callout.

## On the radio

Everything people say is spoken, not only shown: dispatch, the other units, your partner, your officer
(a different voice as Jason and as Lucia) and the drivers and people you talk to. Radio traffic has a
radio filter with squelch; people in front of you sound like they stand outside on the street. When you
ask a question your officer says it and the person answers in their own voice. Drivers and people on
foot get one of several voices (male or female, by their name), so a stop does not sound like the last one.

| When | Your officer says | Dispatch says |
| :--- | :--- | :--- |
| You clock in / out | 10-8 / 10-7 | Copy |
| You take a call | 10-51, en route | |
| You light someone up | 10-50, area, tag in NATO phonetics | Result of the tag check |
| They run | 10-31 | All units |
| You make an arrest | 10-15, one in custody | Copy |
| The stop is over | 10-98 | Copy |

Calls use the state's signal codes: signal 1 for a drunk driver, 10 for a stolen
car, 99 for a hit. Turn the voices off in the F4 menu: **Leonida Patrol: Settings** →
**Dispatch voice**.

## At the driver's window

- **License and ID:** the license card: name, address, date of birth, status,
  warrants and priors.
- **Run the plate:** the registration card: owner, registration, insurance,
  reported stolen.
- **Questions:** five of them. Nervous and drunk drivers give themselves away.
- **Breath test:** blood alcohol against the 0.08 % limit.
- **Order out, frisk, search the car:** for what they carry and what's in the car.
- **Citations** can be issued before or after cuffing. For someone already in custody, choose **Cite** at the stopped car or beside your squad car before transport or booking. Each applicable offence earns XP and duty pay once. Check documents and run tests before issuing unchecked charges. A ticket does not clear grounds for arrest.
- **Arrest** or **let them go**.

## Your career

Open **CAD terminal → Current shift → Next rank** to see the remaining XP, reward amounts and estimated number of tickets or arrests. The rows are alternatives. Your actual progress includes bonuses and penalties.

You start as a Cadet and work up to Captain. Arrests, citations and won pursuits
count, and so does being right. Stations, XP and stats are saved in
`scripts\.data\leonida_patrol.json`.

Stations show a blue shield (police) or a gold star (sheriff) above the building
from 6 m to 100 m away, and a marker on the map named after the nearest police
impound, for example "Key Lento Police Department".

## Not played through yet

These parts are built but haven't been tested in the game. Expect bugs:

- the driving AI: drivers pulling over to the kerb, or fleeing
- "Order out of the vehicle"
- the light bar staying on after you get out
- the license and registration cards (the HUD itself works)
- prisoners getting out at the station and being walked to the door
- the patrol partner, and officers ignoring your drawn gun
- suspect behaviour (running at the lights, flooring it at the stop, ignoring you
  until the siren) and the use-of-force penalty
- calls across the map, and a running stop surviving a mod update
- calls on foot (shoplifting, drunk person, disturbance, suspicious person)
- the locker room and its patrol car
- the weapon store, the patrol car shop and the uniform with your own face
- the new patrol computer (top right), the message cards and the introduction

## Limits

- Suspects are real drivers from the traffic around you. With no traffic nearby,
  dispatch reports the suspect lost.
- The driving AI uses commands that aren't verified for game build 1.0.2.1.
  Each group switches itself off after its first error (`driving ai '...' off`
  in `vise.log`).
- Weapons are bought once in the weapon store and handed out at the start of every shift (the small plugin `leonida_native.asi` hands them out). The taser (Coil Shocker) has its own slot there.
- The game gives no plate text or zone names, so tags are made up per stop and
  areas come from a list of named places.

## The plugins

The plugin `plugins/leonida_ui.asi` draws the locker room, uniform shop, backup menu, weapon store and weapon mods in its own window, so they look sharper. Its source is in [`plugin-ui`](plugin-ui). Without it the game draws them.

The plugin `plugins/leonida_rs.asi` runs backup, locker room, traffic, partner, car parts, teleport and the radio voice. Its source is in [`plugin-rs`](plugin-rs).

The bundled inventory plugin `plugins/leonida_native.asi` is newer than the published inventory source. Keep the bundled binary. Build the separate read-only uniform reader `plugins/leonida_outfit.asi` from `plugin-src` with the VISE SDK and the CMake target `leonida_outfit`. If the reader is missing or a uniform is incomplete, the shop keeps the current outfit.

Run `python tests/run_locker.py` with the Luau CLI on PATH for simulated locker and citizen interaction tests. Run `cargo test --release` from `plugin-rs` for the Rust tests.

## Credits

- Code: [GPL-3.0](LICENSE).
- Retained officer distress lines (`voice\j_od_1.opus` through `j_od_5.opus`) use the Piper voice
  [en_US-ryan-high](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ryan/high),
  trained on RyanSpeech, **CC BY-NC-SA 4.0**. No commercial use.
- New voice clips (`voice\` and `voice\sp\`): **AI-generated speech made with [ElevenLabs](https://elevenlabs.io)**
  text to speech, using stock voices from the ElevenLabs voice library. They are not clones of real people and
  not the voices of the game's characters or actors. Generated on a paid ElevenLabs plan, whose terms allow
  using the output commercially; not part of the GPL license. `lib/leonida_patrol_speech.luau` (which phrase is
  which clip) is generated from the texts in the scripts.
- 10-codes: the Florida Highway Patrol list on RadioReference.
- Built on [VISE](https://github.com/letilav0/VISE) and its UI kit.
- `plugins/leonida_native.asi` (source in [`plugin-src`](plugin-src), built with the VISE C++ SDK): the weapon hand-out and outfit code are ported from vise-menu (MIT) by the VISE authors.

portwatch-verify-pobstipir2s7
