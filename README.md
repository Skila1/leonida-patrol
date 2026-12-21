<p align="center">
  <img src="scripts/leonida_patrol/seal.png" width="88" alt="Leonida Patrol seal">
</p>

# Leonida Patrol

**[Download Skila1's fork](https://github.com/Skila1/leonida-patrol/archive/refs/heads/main.zip)** · [Installation](#installation) · [Controls](#controls) · [Patrol career](#patrol-career) · [Dispatch HQ](#dispatch-hq) · [Changelog](CHANGELOG.md)

Work a patrol shift in GTA VI, take command of a scene or manage a dispatch desk. On the road, you can stop a car, interview each occupant, seat two prisoners and return for evidence. At headquarters, you can assign units to calls and follow their progress over the radio.

This fork started from [version 1.1.12 at the original fork point](https://github.com/Skila1/leonida-patrol/commit/35f6d7edfb329198d2c6ef74563c46b734049f0c). It includes the four merged contributions for patrol actions, impounding, interactive incidents and speech, plus the changes described below. This guide follows the code and default tuning on **Skila1/leonida-patrol main**.

| Requirement | Supported setup |
| --- | --- |
| Game | GTA VI for PC, build 1.0.2.1 |
| Runtime | [VISE](https://github.com/letilav0/VISE) 0.8.0 or newer with its UI kit |
| Input | Controller, keyboard and mouse |
| Progress | Local save for patrol and dispatch careers |

## Installation

1. Close the game. Find the runner folder that contains `vise_core.dll` and `vise.ini`. For VODKA this is typically `%LOCALAPPDATA%\VODKA`.
2. Download and extract [this fork's main branch](https://github.com/Skila1/leonida-patrol/archive/refs/heads/main.zip). Open PowerShell in the extracted folder.
3. Run the installer below. Substitute your runner directory if you use a different location.

```powershell
.\installer\install.ps1 -Target "$env:LOCALAPPDATA\VODKA"
```

The installer copies the scripts, assets and four plugins. It enables the overlay and sets the source limit to at least 262144 bytes and the tick rate to at least 144 Hz. Restart the game after updating any `.asi` file.

<details>
<summary>Manual installation, updates and removal</summary>

Merge the repository's `scripts` and `plugins` folders into the runner folder. Keep the VISE libraries and your existing `scripts\.data` directory. Check these values under `[vise]` in `vise.ini`.

```ini
enable_overlay = true
max_source_bytes = 262144
tick_hz = 144
```

Back up `scripts\.data\leonida_patrol.json` before changing installations. To remove the mod while keeping your save, close the game and run the following from the extracted repository.

```powershell
.\installer\install.ps1 -Target "$env:LOCALAPPDATA\VODKA" -Uninstall
```

</details>

## First shift

1. **Clock in** at Key Lento PD, Watson Bay PD, Hamlet PD, Mariana County Sheriff's Department or Southwind National Coast Guard. Use the station prompt or the duty shortcut. A fresh save starts with **$750 in duty pay**.
2. **Open the locker room** at the station. Choose a uniform, equip your duty weapons and select **Patrol car shop** to set a route to the motor pool. Parked police cars may be locked.
3. **Choose a car.** Use LB and RB to browse, A to buy or customize, X to take an owned vehicle and B to leave. Depending on the model, you can change the paint, livery, lighting, push bar and cage.
4. **Start patrol.** Accept a radio call or pull over a vehicle yourself. Follow the yellow route to a call and look for the red subject marker. Walk up to the driver's window and press D-pad Left again.
5. **End your shift** at a station to review your activity, pay, XP and reputation. For a guided introduction, open **F4 → Extensions & Custom Menus → Leonida Patrol → Introduction**.

## Controls

| Action | Controller | Keyboard |
| --- | --- | --- |
| Go on or off duty at a station | LB + D-pad Down | Alt+P |
| Accept a call or supervisor request | D-pad Right | Alt+Y |
| Pull over, talk or interact | D-pad Left | Alt+R |
| End a stop or cancel a call | LB + D-pad Left | Alt+X |
| Request backup or services | Hold D-pad Up | Alt+B |
| Request prisoner transport | RB + D-pad Right | Alt+T |
| Open patrol CAD in a vehicle | RB + D-pad Left | Alt+D |
| Toggle emergency lights | RB + D-pad Up or tap L3 | Q |
| Toggle siren | RB + D-pad Down or double-tap L3 | G or tap Alt |
| Cycle light pattern | — | Shift+Q |
| Open or close Hamlet PD gate | Tap L3 in a vehicle within 30 m | Alt+O |
| Give a command while aiming | X | Alt+G |
| Toggle patrol HUD | F4 settings | Alt+H |

At the Hamlet gate, the horn shortcut takes priority over the usual L3 light controls. Use RB + D-pad Up or Down there for lights and siren.

**Menus.** Use the D-pad or left stick to navigate, A to select and B to go back. Keyboard equivalents are the arrow keys, Enter and Backspace. In supported menus, left-click a row or button and right-click to go back. In CAD and Dispatch HQ, click once to select a row, then click it again or use the action button to confirm.

Menus keep their place when you return. Questions, checks, tests, frisks and citations can stay open while you work. Status labels show what you have already done. Long lists scroll, and the fallback menu splits them across pages. The mod suppresses gameplay actions and patrol shortcuts while navigating and releases them after the closing frame.

## Traffic and citizen encounters

**Traffic stops.** The radar tracks vehicles ahead. Watch for traffic events, stolen cars, expired registrations, suspected impairment, reckless driving and pursuits. Drivers may comply, stall, flee or fight. They aim for the roadside, but a missing shoulder or a stop short of the planned spot no longer cancels the encounter.

**Checks and evidence.** Ask for ID, run the plate and compare the document cards with the driver's answers. Check for warrants, insurance and registration problems. Use breath and drug tests, walk-and-turn, one-leg stand and eye checks. A vehicle inspection can reveal equipment violations.

**Pedestrians.** Approach a civilian on foot, press D-pad Left or Alt+R and choose **Move along**. Normal greetings and taunts stay available without an automatic mod prompt. There is a 20% chance of refusal, which gives grounds for arrest under the mod's rules. You can also let the person go. During other encounters, use the available commands to ask someone to raise their hands, step out or stay put.

### Arrest, citations and vehicle searches

1. **Cuff the subject.** A resisting subject may break free. The arrest animation positions the subject in front of you, facing away. Cuffing leaves the encounter open for questioning, a frisk, follow or wait orders, citations and uncuffing.
2. **Write applicable tickets.** The list marks charges as **Valid**, **Unchecked**, **N/A** or **Issued**. A supported ticket earns more than an unchecked one. Each offence pays once. A ticket leaves any grounds for arrest in effect.
3. **Take custody.** Approach the squad car and choose **Seat prisoner**, or get in to start boarding. Two rear seats are available for prisoners. Before transport or booking, you can still choose **Cite** beside the squad car or at the retained vehicle.
4. **Return to the stopped vehicle.** Contact each remaining passenger separately. Once the vehicle is empty, search the driver side, passenger side, rear seats and trunk. **Senior Officer** unlocks **Search entire vehicle** from any side. Stay within 160 m until finished. Evidence found after seating the driver can still update the case.
5. **Arrange booking.** Escort prisoners to the station entrance for full booking XP or request transport for a smaller reward. Senior Officers can delegate booking to an available junior officer.

**Search authority.** With the consent setting enabled, ask for consent or establish probable cause. Evidence from an unauthorized search can be rejected in court and the search can cost XP and reputation. The Senior Officer shortcut keeps these checks.

**Impounding.** Use the stop menu or the nearby vehicle's impound prompt. Document a reason such as an arrest, a stolen vehicle, invalid documents, unsafe equipment or evidence from a lawful search. Oversized vehicles are excluded. A failed tow can be retried without a payout. The truck can approach from any side and attach the car level behind it. The 5–10 second arrival target depends on clearance, traffic and model loading.

## Calls and investigations

The patrol catalog contains **35 call types**. Dispatch normally waits 45–110 seconds between offers when you are available. You have 20 seconds to accept. Rank, reputation, time of day and recent calls affect the selection.

| Call group | Examples |
| --- | --- |
| Traffic | Suspended licence, stolen vehicle, hit and run, street racing, wrong-way driver, accident |
| Pursuits and emergencies | Wanted fugitive, armed robbery suspect, shots fired, pursuit in progress |
| Foot patrol | Shoplifting, public intoxication, suspicious person, drug activity, trespassing |
| Interactive incidents | Domestic disturbance, bar fight, detained shoplifter, loud party, refusal to leave, vehicle break-in |
| Other interactive incidents | Robbery in progress, welfare check, missing person, hit-and-run witness, road-rage victim, abandoned vehicle |

Use **About the call** to compare witness accounts, separate people, examine evidence and choose who to detain. You can arrange medical help, return a missing person or have a vehicle removed. Outcomes vary between calls. Case notes and court reviews explain which decisions and evidence held up.

Radio traffic includes area names, phonetic plate readouts, ten-codes, pursuit updates and officer distress calls. Questions and replies use character and civilian voice clips. Text remains available when a phrase has no matching audio.

## Working with other officers

**Approach a patrol.** Press D-pad Left within 4.5 m of an officer on foot or within 7 m of an officer in a stopped vehicle. If you are driving, stop first. Choose **What's going on?** for a briefing. The mod checks whether a nearby officer is targeting you and clears that hostility while you are on duty. Ambient officers can report only what the mod can observe.

**Partners and orders.** Ask an available officer to ride with you, wait, rejoin you or end the partnership. From Senior Officer, you can direct an available officer to step out, hold position, follow, watch a suspect or patrol independently. Temporary orders expire after a minute. You can request traffic control at a stopped car or release a backup unit. Officers already on assignments have fewer options.

**Supervisor requests.** From Sergeant, officers may request assistance with a detained shoplifter, trespass, a vehicle break-in or a bar fight. Accept with D-pad Right, follow the route and meet the officer at the white marker. If the officer cannot spawn, dispatch provides the briefing over the radio.

| Your choice | What happens |
| --- | --- |
| Assist with the investigation | The officer watches the suspect while you investigate. |
| Take over the call | You lead the incident and can issue your own orders. |
| Have the unit handle it | The requesting unit keeps the call and you return to patrol. |

### Backup and emergency services

Hold **D-pad Up** to request police backup, pursuit units, lane protection, an ambulance or a tow. You can also receive officer-down calls and respond to another unit's distress signal.

An NPC attacking you while you are on duty triggers automatic backup, including during an existing call. The mod checks for ongoing combat after a script reload. Repeated hits during one fight share the same response.

| Patrol rank | Automatic response |
| --- | --- |
| Cadet through Officer III | Three patrol cars and their officers |
| Senior Officer and above | Five patrol cars, a Police Riot with two SWAT officers and a Police Maverick with a pilot and rifle gunner |

When you are swimming or aboard a boat, automatic backup and police backup requests send police boats in place of road units. Senior Officers get tactical crews and air support. Boats stay on the water with their crews aboard. Road units also check for submerged spawn points near the shoreline.

Responders have map markers. They drive in, dismount and engage attackers while the helicopter moves into a hover. The mod protects responders from damage by the player's group. If the runner lacks group-specific protection, it uses full invulnerability for those units.

You can leave the officers fighting at the scene. The response clears after **more than 20 consecutive seconds beyond 300 m** from the original incident. Returning within 300 m resets the timer. Going off duty clears the response. The mod leaves a vehicle you are occupying in place.

Ten seconds is the deployment target. Terrain, streaming and engine limits can reduce the number of units that arrive. The log records spawns, deployment and a visibility check separately.

## Patrol career

The default ranks come from the [shipped tuning](scripts/lib/leonida_patrol_tuning.luau). Custom settings can change the thresholds, prices and rewards.

| Rank | Patrol XP | Rank | Patrol XP |
| --- | ---: | --- | ---: |
| Cadet | 0 | Corporal | 2,500 |
| Officer I | 250 | Sergeant | 3,750 |
| Officer II | 500 | Lieutenant | 5,000 |
| Officer III | 750 | Captain | 8,000 |
| Senior Officer | 1,250 | | |

You earn duty pay alongside XP. The default rate is $1.50 per positive XP. A ticket backed by a check earns 50 XP, a lawful arrest earns 100 XP and personal booking adds 80 XP. Prisoner transport adds 40 XP. The fine printed on a ticket is the driver's charge.

Three shift goals offer bonus XP. Complaints, wrongful arrests, contested tickets, unlawful searches and unjustified force can cost XP and reputation. Low reputation restricts serious calls and can lead to suspension.

### Patrol CAD

Use **RB + D-pad Left** in a vehicle or **Locker room → CAD terminal** on duty.

- **Current shift** shows officer status, nearby station routing, active stop details and prisoners. **Next rank** shows remaining XP and estimates how many tickets, arrests or bookings would earn it. Each row is an alternative way to reach the threshold.
- **Reports** contains patrol records and completed dispatch outcomes.
- **Internal affairs** handles missing prisoner intakes. A delegated pickup has a 4% chance of a payoff. Audit GPS and intake records, review body-camera evidence and interview the officer. You can authorize an arrest or dismiss the case and reinstate the officer. Every third corruption arrest promotes you one patrol rank up to Captain.

![Patrol CAD showing example XP and interaction estimates for promotion to Corporal](.github/patrol-cad.png)

## Dispatch HQ

Finish your active call, go on duty at a police or sheriff station and open **Locker room → Dispatch HQ** on foot. Dispatch has its own career and three work areas.

1. **Call queue.** Review 911 calls, reports and anonymous tips. Select a call to see its location, priority, details and staffing needs. Choose **Assign** and select an available unit.
2. **Unit board.** Track officers on patrol, en route, on scene or unavailable. Assign a free unit to patrol or recall a responder. Units already assigned can finish work after you leave HQ.
3. **Radio log.** Review the last 24 transmissions, including orders, acknowledgments and arrivals. Voice playback depends on your settings and available clips.

![Dispatch HQ showing the incident queue, map, unit positions and radio acknowledgment](.github/dispatch-hq.png)

| Dispatch rank | Dispatch XP | Units |
| --- | ---: | ---: |
| Call taker | 0 | 3 |
| Dispatcher | 100 | 5 |
| Senior dispatcher | 300 | 7 |
| Dispatch supervisor | 650 | 9 |

Bank robberies and terrorist attacks need two units. Dispatch supervisors can enlist the **National Guard** in place of one, with a local unit still required to lead.

Use **X** or Space to set a waypoint and **Y** or F to zoom. With the updated overlay, click a marker to select a call or click the map background to zoom. The illustrated chart uses the mod's location catalog. Roads and shorelines are approximate. The console also places incident markers on the game map while open.

Dispatch simulates the roster, incidents, Guard support and Internal Affairs decisions. Driving to a dispatch marker does not spawn a playable patrol call. To join an officer in person, accept a supervisor request during patrol.

## Locker room and equipment

- **Uniforms.** Choose a department and adjust individual clothing slots. Save your current look for the session or switch back to the standard uniform. **Reapply uniform** rebuilds your selection for free. The shop waits for a complete outfit before applying it. After damage or a swim transition, the mod tries to restore the approved uniform. If the saved outfit handle has expired, it rebuilds the saved selection.
- **Supplies.** Buy first aid, ammo, armour or a full restock. Armour refills leave your clothing alone. Change the visible vest under **Uniform shop → Vest**. A standalone armour refill costs nothing when protection is full.
- **Weapons.** Buy unlocked weapons once, choose what to carry and modify supported weapons by slot. The taser has its own slot. Your selected loadout is issued at the start of a shift.
- **Vehicles.** Retrieve an owned car with **Bring my car**, repair and wash it for $100 or refuel for $25. Traffic can move aside for emergency lights. Light and siren jobs stop when you change vehicles.

## Settings and troubleshooting

Open **F4 → Extensions & Custom Menus**.

| Page | Options |
| --- | --- |
| Leonida Patrol | Duty, call requests, stops, backup, transport, partner dismissal, radio, controls and introduction |
| Settings | Dispatch voice and chatter, HUD, station markers, suspect spawning, consent, sobriety tests, inspection, resistance, impounds, goals, animal filtering and uniform preferences |
| Call types | Enable or disable individual patrol calls |
| Places | Save locations, teleport, relocate the patrol car shop and manage up to 32 stations |
| XP and money | Adjust patrol XP and duty pay |
| Test calls and Test tools | Optional pages enabled under Settings |

**Experimental officer mode can crash the game.** Avoid saving while playing as a borrowed officer.

If menus or controls misbehave, restart after updating all four plugins. The mod checks driver and vehicle handles before reissuing traffic commands. It caches unchanged menu frames and falls back to the game renderer if the overlay rejects a frame. Mouse input and chart cropping require the updated native overlay. If the uniform reader is missing or returns incomplete data, the shop keeps the current outfit.

| Plugin | Purpose |
| --- | --- |
| `leonida_native.asi` | Inventory, weapon handout and spawn support |
| `leonida_outfit.asi` | Read-only outfit validation |
| `leonida_rs.asi` | Backup, traffic, equipment, radio playback and other game services |
| `leonida_ui.asi` | Native menu rendering, map images and mouse input |

Check `vise.log` in the runner folder for `leonida_patrol`, `rapid response`, `leonida_ui` and `leonida_rs`. Include the relevant lines, game build, current rank and input device when [reporting an issue](https://github.com/Skila1/leonida-patrol/issues).

<details>
<summary>Development and regression tests</summary>

The [main Luau script](scripts/leonida_patrol.luau) loads the [gameplay modules](scripts/lib). The Rust services and UI live in [plugin-rs](plugin-rs) and [plugin-ui](plugin-ui). The bundled inventory plugin is newer than the published C++ inventory source. Keep the bundled binary when building the separate `leonida_outfit` CMake target from [plugin-src](plugin-src) with the VISE SDK.

Run these from the repository root with Python, the Luau CLI and Rust installed. The Luau tests simulate the game host. Live testing is still needed for driving, animations, rendering and game-specific behavior.

```powershell
python tests/run_locker.py
cargo test --release --manifest-path plugin-rs/Cargo.toml
cargo test --release --manifest-path plugin-ui/Cargo.toml
```

</details>

## Credits and licensing

**Original mod by [Zockernext](https://github.com/Zockernext/leonida-patrol).** This fork is maintained at [Skila1/leonida-patrol](https://github.com/Skila1/leonida-patrol).

- Code is distributed under [GPL-3.0](LICENSE). VISE provides the runtime and UI kit. The inventory plugin incorporates work from VISE's MIT-licensed vise-menu.
- The officer distress clips `j_od_1.opus` through `j_od_5.opus` use the [Piper en_US-ryan-high voice](https://huggingface.co/rhasspy/piper-voices/tree/main/en/en_US/ryan/high), trained on RyanSpeech. These clips are licensed under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) for noncommercial use.
- The other generated speech uses stock [ElevenLabs](https://elevenlabs.io) voices. Those clips are separate from the GPL code license. The [speech index](scripts/lib/leonida_patrol_speech.luau) maps phrases to recordings.
- Radio ten-codes draw on the Florida Highway Patrol list on RadioReference.
