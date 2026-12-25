# Breachpoint Development Roadmap

This is the master implementation checklist. Tasks are granular and should be marked complete only after implementation, review, and relevant verification. Items below are planned work, not claims that the features already exist.

## Product direction and constraints

- Engine: Godot 4, Mobile renderer baseline.
- Platforms: iOS and Android first; desktop is a development/test target.
- Genre: 3D first-person shooter with realistic visual direction.
- Primary mode: fully playable offline single-player.
- Local gameplay means the core game works without an account, internet connection, backend, or remote server.
- LAN multiplayer is an optional, separate milestone. It must never be a dependency for offline single-player.
- Builds: separate manual GitHub Actions workflows for an unsigned iOS IPA and unsigned Android APK.
- Unsigned artifacts are for development/testing. They are not App Store or Play Store ready signed releases.
- Current state: early procedural-geometry prototype.

## Phase 0: Project foundation and engineering standards

- [ ] Define the game's pitch, setting, tone, target audience, and core gameplay loop.
- [ ] Define vertical-slice scope and explicitly defer unrelated features.
- [ ] Set minimum supported iOS version and Android API level.
- [ ] Define minimum GPU, RAM, storage, and performance targets.
- [ ] Pin the exact Godot 4.x version for developers and CI.
- [ ] Pin compatible Godot export templates and document installation.
- [ ] Document architecture: scenes, scripts, resources, signals, autoloads.
- [ ] Establish naming conventions for scenes, scripts, resources, nodes, and signals.
- [ ] Establish GDScript formatting, linting, static-analysis, and warning policies.
- [ ] Add .gitignore rules for Godot cache, generated exports, editor state, and local secrets.
- [ ] Separate source assets from generated/imported assets.
- [ ] Add an asset licensing and attribution policy.
- [ ] Document clean setup on Windows, macOS, and Linux.
- [ ] Document troubleshooting for export templates, Android SDK, JDK, Xcode, and signing.
- [ ] Add changelog and release/versioning conventions.
- [ ] Define branch protection and required CI checks.
- [ ] Add project health checks for the main scene and required folders.
- [ ] Ensure clean clones do not depend on machine-specific absolute paths.

## Phase 1: Core architecture and lifecycle

- [ ] Create a game/session manager with boot, menu, loading, playing, paused, game-over, and results states.
- [ ] Implement safe scene transitions with loading feedback.
- [ ] Prevent duplicate managers and duplicate signal connections.
- [ ] Define a central event/signal strategy without tightly coupled global state.
- [ ] Separate player, weapon, enemy, world, UI, audio, save, and session responsibilities.
- [ ] Define typed data resources for weapons, enemies, pickups, missions, and difficulty.
- [ ] Centralize tunable gameplay constants.
- [ ] Add deterministic random seeds for reproducible tests.
- [ ] Handle application focus loss, backgrounding, resume, and shutdown.
- [ ] Pause gameplay safely during phone calls and OS overlays.
- [ ] Restore correct state after temporary interruptions.
- [ ] Clean up timers, async operations, spawned enemies, and scene-owned nodes.
- [ ] Add structured debug logging with levels and useful context.
- [ ] Add a debug-only overlay for FPS, frame time, memory, draw calls, and object counts.

## Phase 2: Offline/local gameplay foundation

The campaign must remain fully playable in airplane mode. No account, login, backend, remote config, analytics, ads, or server response may gate core gameplay.

- [ ] Audit every gameplay path for accidental network dependencies.
- [ ] Boot directly to the local main menu without internet.
- [ ] Package all core assets locally or load them from local user storage.
- [ ] Keep mission definitions and enemy data available offline.
- [ ] Implement local profile creation without account registration.
- [ ] Store settings locally and load them before gameplay starts.
- [ ] Implement local save slots or profile-based saves.
- [ ] Persist campaign progress, mission completion, unlocks, and statistics.
- [ ] Persist audio, graphics, control, and accessibility settings.
- [ ] Add versioned save schemas and migration support.
- [ ] Write saves atomically to avoid corruption on termination.
- [ ] Keep a recoverable previous save or backup.
- [ ] Handle invalid, missing, truncated, or outdated save files.
- [ ] Add a reset-progress flow with explicit confirmation.
- [ ] Close and reopen the app without losing committed progress.
- [ ] Support pause, resume, restart, and replay entirely offline.
- [ ] Add an offline test mode that runs with network access unavailable.
- [ ] Verify no login, analytics, remote config, ads, or server dependency blocks local play.
- [ ] Document any future online-only features and keep them optional.

## Phase 3: Player controller and camera

- [ ] Replace prototype movement with a production-ready first-person controller.
- [ ] Add configurable walk and sprint speeds.
- [ ] Tune acceleration, deceleration, and movement responsiveness.
- [ ] Implement jump and landing state handling.
- [ ] Implement crouch with capsule resizing and camera height changes.
- [ ] Consider slide movement with stamina/cooldown rules.
- [ ] Prevent movement through walls, floors, props, and moving obstacles.
- [ ] Handle stairs, slopes, ledges, and uneven terrain.
- [ ] Add coyote time and jump buffering if appropriate.
- [ ] Add adjustable head bob with accessibility toggle.
- [ ] Add landing camera feedback without inducing motion sickness.
- [ ] Implement camera pitch limits and stable yaw handling.
- [ ] Add independent mouse, controller, and touch sensitivity.
- [ ] Add touch aim acceleration/deceleration settings.
- [ ] Add optional gyro aiming with calibration and sensitivity controls.
- [ ] Add adjustable FOV with mobile-safe defaults.
- [ ] Add controller support and remappable bindings.
- [ ] Keep keyboard/mouse support for desktop development.
- [ ] Test movement and camera behavior at low and high frame rates.

## Phase 4: Weapons and combat

- [ ] Create reusable weapon base class and weapon data resources.
- [ ] Add weapon equip, unequip, switching, and slot management.
- [ ] Implement assault rifle with configurable damage, fire rate, range, spread, and magazine.
- [ ] Implement semi-auto, burst, and automatic firing modes.
- [ ] Add reload timing, interruption, and empty-magazine behavior.
- [ ] Prevent firing while reloading, switching, dead, or otherwise unable.
- [ ] Implement hitscan raycasts with correct collision masks and hit filtering.
- [ ] Add projectile weapons as a separate reusable path.
- [ ] Add per-weapon recoil and camera kick.
- [ ] Add hip-fire and aim-down-sights.
- [ ] Add ADS FOV and sensitivity scaling.
- [ ] Add weapon sway and movement bob with disable options.
- [ ] Add muzzle flash, tracer, shell casing, and impact effects.
- [ ] Add surface-aware impacts for metal, concrete, dirt, glass, and character materials.
- [ ] Add bullet penetration only where level collision data supports it.
- [ ] Add damage falloff and head/body/limb hit zones.
- [ ] Add critical-hit feedback and optional hit markers.
- [ ] Add weapon pickup and ammo pickup interactions.
- [ ] Add ammo reserve limits and configurable starting loadouts.
- [ ] Add weapon switching for keyboard, controller, and touch.
- [ ] Add fire, reload, inspect, equip, and sprint weapon animations.
- [ ] Add dry-fire feedback and empty-ammo HUD state.
- [ ] Add a development-only weapon tuning panel.

## Phase 5: Enemy AI and encounters

- [ ] Create enemy base with health, armor, movement, perception, and attack components.
- [ ] Replace direct pursuit with NavigationRegion3D navigation.
- [ ] Bake and validate navigation meshes for each arena.
- [ ] Add line-of-sight checks and obstruction-aware perception.
- [ ] Add hearing events for gunshots and player movement.
- [ ] Add idle, patrol, investigate, alert, chase, attack, cover, stagger, and dead states.
- [ ] Add attack wind-up and recovery so attacks are readable and avoidable.
- [ ] Add ranged enemy attacks.
- [ ] Add melee enemy attacks with range and hit timing.
- [ ] Add configurable enemy accuracy and reaction-time difficulty.
- [ ] Add cover selection and movement between cover points.
- [ ] Add flanking behavior with fairness limits.
- [ ] Add local squad coordination without network dependency.
- [ ] Add spawn points and encounter volumes.
- [ ] Prevent enemies spawning in the player's view or inside geometry.
- [ ] Prevent enemy navigation from pushing enemies through geometry or one another.
- [ ] Add hit reactions, stagger, death, and despawn handling.
- [ ] Add enemy health/armor variants with clear visual identification.
- [ ] Add at least three enemy archetypes.
- [ ] Add boss framework with phases and telegraphed attacks.
- [ ] Add difficulty profiles for health, damage, accuracy, and encounter composition.
- [ ] Throttle distant enemy AI updates.
- [ ] Test perception, navigation, attacks, damage, death, and despawning.

## Phase 6: Levels and environment

- [ ] Replace prototype arena primitives with a modular environment kit.
- [ ] Establish world scale, grid, collision, and modular snapping standards.
- [ ] Build a greybox arena around cover, sightlines, and encounter pacing.
- [ ] Build a polished vertical-slice combat level.
- [ ] Add believable terrain, walls, floors, ceilings, doors, stairs, and structural props.
- [ ] Add cover with correct collision and weapon visibility behavior.
- [ ] Add interactive doors, switches, elevators, and mission objects.
- [ ] Add destructible/reactive props where performance permits.
- [ ] Add baked lighting for static environments where appropriate.
- [ ] Use dynamic lighting only where it improves gameplay.
- [ ] Add reflection/environment probes where useful.
- [ ] Add fog, sky, atmosphere, and post-processing tuned for mobile.
- [ ] Add environment audio zones and reverb.
- [ ] Add navigation blockers for doors and dynamic obstacles.
- [ ] Add occlusion culling and visibility ranges for large scenes.
- [ ] Add level streaming or segmented loading for larger missions.
- [ ] Add checkpoints and mission restart points.
- [ ] Recover safely when player/enemies fall out of bounds.
- [ ] Define environment art budgets for texture size, material count, and geometry.
- [ ] Document 3D asset import and validation.

## Phase 7: Missions and progression

- [ ] Design the first playable mission with clear objectives and completion criteria.
- [ ] Implement reusable data-driven mission objectives.
- [ ] Add objective tracking and world markers.
- [ ] Add mission start, checkpoint, success, failure, and restart flows.
- [ ] Add briefing and results screens.
- [ ] Add campaign chapter and mission selection.
- [ ] Add locked/unlocked mission progression.
- [ ] Add optional objectives and reward criteria.
- [ ] Track eliminations, accuracy, damage, time, and mission score locally.
- [ ] Add difficulty selection and persistence.
- [ ] Add replay without corrupting campaign progression.
- [ ] Keep wave survival as a separate mode from campaign state.
- [ ] Add wave pacing, spawn budgets, and between-wave downtime.
- [ ] Add locally stored rewards and unlocks.
- [ ] Add complete game-over and retry flow.
- [ ] Add first-run tutorial for movement, aiming, firing, reloading, and objectives.

## Phase 8: Mobile controls and device UX

- [ ] Redesign prototype touch controls into a responsive mobile HUD.
- [ ] Add configurable left movement joystick with dead zone and dynamic/static modes.
- [ ] Add right-side look region that does not steal button touches.
- [ ] Add fire, aim, reload, jump, crouch, sprint, interact, and weapon-switch controls.
- [ ] Support simultaneous movement, looking, aiming, and firing with multiple fingers.
- [ ] Track touch IDs independently so one finger cannot cancel another action.
- [ ] Prevent HUD buttons from triggering camera-look gestures.
- [ ] Add adjustable button size, position, opacity, and layout presets.
- [ ] Add left-handed control layout.
- [ ] Detect controllers and show appropriate HUD hints.
- [ ] Support safe areas, notches, rounded corners, and home indicators.
- [ ] Support common phone and tablet aspect ratios.
- [ ] Ensure touch targets meet mobile usability guidelines.
- [ ] Add configurable haptics/vibration.
- [ ] Add dismissible and replayable touch tutorial overlays.
- [ ] Test small phones, large phones, and tablets.
- [ ] Test touch behavior when system overlays appear.

## Phase 9: UI, menus, HUD, and accessibility

- [ ] Create polished boot and splash flow.
- [ ] Create main menu with campaign, survival, settings, and exit actions.
- [ ] Add local profile and save-slot selection.
- [ ] Add mission selection and briefing screens.
- [ ] Add pause menu with resume, restart checkpoint, settings, and return-to-menu.
- [ ] Add results screen with score breakdown and progression.
- [ ] Rebuild HUD with health, armor, ammo, weapon, objective, and interaction state.
- [ ] Add damage direction indicators and low-health feedback.
- [ ] Add crosshair customization and aim-state feedback.
- [ ] Add objective and combat event notifications.
- [ ] Add loading screens with progress and gameplay tips.
- [ ] Add confirmation dialogs for destructive actions.
- [ ] Add consistent navigation, focus, and back-button behavior.
- [ ] Scale UI for phone, tablet, and desktop.
- [ ] Add text scaling and high-contrast UI.
- [ ] Add color-blind-friendly indicators that do not rely on color alone.
- [ ] Add subtitles and caption settings.
- [ ] Add reduced camera motion, reduced flash, and screen-shake controls.
- [ ] Add remappable controls and input legend.
- [ ] Ensure text readability across resolutions and languages.
- [ ] Add localization infrastructure and externalized strings.

## Phase 10: Audio and feedback

- [ ] Define audio buses for master, music, ambience, weapons, enemies, and UI.
- [ ] Add master/music/SFX/voice volume settings.
- [ ] Add spatial weapon, enemy, and environment audio.
- [ ] Add weapon fire, reload, dry-fire, impact, and casing sounds.
- [ ] Add enemy alert, attack, hit, pain, and death sounds.
- [ ] Add surface-dependent footsteps.
- [ ] Add ambient loops and localized sound emitters.
- [ ] Add mission music and dynamic combat intensity where appropriate.
- [ ] Add UI, objective, warning, and results sounds.
- [ ] Add audio pooling/concurrency limits to prevent sound spam.
- [ ] Add captions for important gameplay audio.
- [ ] Add audio ducking for pause, menu, and critical events.
- [ ] Add haptic feedback for firing, damage, and important events.
- [ ] Verify audio focus and interruption behavior on iOS and Android.

## Phase 11: Visual effects and animation

- [ ] Add first-person weapon and hand rigs.
- [ ] Add weapon idle, fire, reload, sprint, and inspect animations.
- [ ] Add enemy locomotion, aim, attack, hit, stagger, and death animations.
- [ ] Add animation state machines and transition validation.
- [ ] Add muzzle flash and smoke.
- [ ] Add bullet impact particles and decals with lifetime limits.
- [ ] Add explosions with distance-based damage and falloff.
- [ ] Add configurable impact effects and accessibility controls.
- [ ] Pool shell casings and frequent particles.
- [ ] Add dust, sparks, and environmental debris.
- [ ] Add damage feedback without obscuring screen center.
- [ ] Add GPU/CPU particle budgets for low-end devices.
- [ ] Add LODs and animation throttling for distant actors.

## Phase 12: Performance, memory, and stability

- [ ] Define frame-rate targets for minimum, recommended, and high-end devices.
- [ ] Profile on representative Android and iOS hardware.
- [ ] Measure CPU, GPU, frame pacing, draw calls, memory, and thermal behavior.
- [ ] Add scalable quality presets.
- [ ] Add bounded dynamic resolution scaling.
- [ ] Optimize materials and reduce unnecessary material variants.
- [ ] Use supported mobile texture compression formats.
- [ ] Set texture import limits for target hardware.
- [ ] Add mesh LODs and distance-based visibility.
- [ ] Use occlusion culling where it measurably helps.
- [ ] Pool bullets, impacts, casings, and effects.
- [ ] Avoid per-frame allocations in hot gameplay loops.
- [ ] Throttle distant AI updates.
- [ ] Limit shadow resolution and shadow-casting lights on low settings.
- [ ] Set budgets for enemies, particles, decals, and audio voices.
- [ ] Handle memory pressure gracefully.
- [ ] Verify no unbounded node, signal, timer, or resource growth.
- [ ] Run a 30-minute survival soak test on a mid-range device.
- [ ] Run repeated scene load/unload tests and monitor memory recovery.
- [ ] Verify thermal throttling does not make gameplay unusable.
- [ ] Add privacy-conscious crash diagnostics.

## Phase 13: Local multiplayer and LAN play (optional)

Offline single-player is mandatory. LAN multiplayer is an additional feature and must not become a dependency for the campaign.

- [ ] Decide whether local multiplayer means same-device split-screen, local Wi-Fi/LAN, or both.
- [ ] Document player-count and device-performance limits.
- [ ] Design an authority model for locally hosted sessions.
- [ ] Add LAN host discovery without central matchmaking.
- [ ] Add host/join flows and local network permission handling.
- [ ] Add timeout, disconnect, reconnect, and host migration decisions.
- [ ] Add lobby settings for map, mode, time limit, and player limit.
- [ ] Add local lobby with ready state and player names.
- [ ] Assign input devices for multiple local players if split-screen is selected.
- [ ] Add split-screen camera and UI only if selected.
- [ ] Replicate player transforms, movement, weapon state, and combat events.
- [ ] Add host-authoritative hit validation.
- [ ] Add latency simulation and packet-loss testing.
- [ ] Prevent multiplayer state from corrupting campaign saves.
- [ ] Test LAN sessions on at least two physical devices.
- [ ] Verify the game remains fully functional when multiplayer is unavailable.

## Phase 14: Save data, settings, and content management

- [ ] Define stable save schema and schema version.
- [ ] Add atomic save writes and backup rotation.
- [ ] Add save migration tests.
- [ ] Add save corruption recovery and user-facing errors.
- [ ] Add settings for controls, audio, graphics, gameplay, and accessibility.
- [ ] Persist control layout per device orientation.
- [ ] Persist graphics presets with safe fallback for unsupported settings.
- [ ] Add local content manifest and asset integrity checks.
- [ ] Keep optional downloadable content out of the offline critical path.
- [ ] Add storage usage reporting and safe cache cleanup.
- [ ] Ensure cache cleanup never deletes campaign saves or settings.

## Phase 15: Automated tests and quality gates

- [ ] Add headless Godot project import to CI.
- [ ] Add GDScript parse and static-analysis checks.
- [ ] Fail CI on new script errors.
- [ ] Add scene/resource load smoke tests.
- [ ] Test game state transitions.
- [ ] Test player movement and collision.
- [ ] Test camera pitch, yaw, and sensitivity.
- [ ] Test weapon firing, cooldown, reload, and ammo.
- [ ] Test hit detection and damage filtering.
- [ ] Test enemy AI states and navigation.
- [ ] Test wave spawning and completion.
- [ ] Test local save/load and migrations.
- [ ] Test offline mode with network unavailable.
- [ ] Test UI scenes and control bindings.
- [ ] Test keyboard, controller, and simulated multi-touch input.
- [ ] Add performance smoke tests with representative enemy counts.
- [ ] Add soak tests for memory and object leaks.
- [ ] Validate import/export of required scenes and resources.
- [ ] Upload test reports to each CI run.
- [ ] Keep fixtures deterministic and clean up generated data.
- [ ] Require mandatory tests to pass before release.
- [ ] Add manual device QA checklist for touch, audio, lifecycle, and performance.
- [ ] Verify tests detect a deliberately introduced regression.

## Phase 16: Android unsigned APK export

Deliver an unsigned .apk for local testing. Do not require a keystore or release-signing credentials.

- [ ] Configure Android package name, app label, version code, and version name.
- [ ] Configure supported Android architectures, prioritizing arm64-v8a.
- [ ] Configure minimum and target Android SDK levels.
- [ ] Pin Android SDK, build-tools, platform-tools, and compatible JDK in CI.
- [ ] Install matching Godot Android export templates in CI.
- [ ] Add a reproducible Godot Android export preset.
- [ ] Configure landscape orientation and screen behavior.
- [ ] Configure app icon, adaptive icon, and splash assets.
- [ ] Configure only required Android permissions.
- [ ] Configure mobile renderer and texture compression compatibility.
- [ ] Add a manual GitHub Actions workflow dedicated to Android APK export.
- [ ] Add workflow inputs for build mode where supported.
- [ ] Ensure APK export has signing disabled and requires no keystore secrets.
- [ ] Verify the generated artifact is a valid APK archive.
- [ ] Verify package metadata, application ID, version, and ABI contents.
- [ ] Run APK structural validation in CI.
- [ ] Upload unsigned APK as a versioned Actions artifact.
- [ ] Include commit SHA, branch, Godot version, and build mode in artifact metadata.
- [ ] Keep Android failures isolated from iOS export.
- [ ] Document local APK installation and Android install-time signature requirements.
- [ ] Install and launch on physical Android hardware.
- [ ] Verify touch, audio, save persistence, pause/resume, and offline gameplay.
- [ ] Verify arm64 behavior on a representative mid-range Android phone.

## Phase 17: iOS unsigned IPA export

Deliver an unsigned .ipa for development/testing. It is not an App Store-ready signed build. Device installation may require a later authorized signing/provisioning step depending on the installation method.

- [ ] Configure bundle identifier, display name, version, and build number.
- [ ] Configure minimum iOS version and supported device families.
- [ ] Install matching Godot iOS export templates in CI.
- [ ] Configure reproducible Godot iOS export preset.
- [ ] Configure landscape orientation and safe-area behavior.
- [ ] Configure app icon, launch screen, and required metadata.
- [ ] Audit privacy declarations and required-reason API usage.
- [ ] Add only required capabilities and permissions.
- [ ] Add a manual GitHub Actions workflow dedicated to iOS export on macOS.
- [ ] Export the Godot iOS Xcode project using the pinned engine version.
- [ ] Build with code signing disabled.
- [ ] Package the resulting .app under a correctly structured Payload directory.
- [ ] Create the .ipa archive from the Payload directory.
- [ ] Verify the IPA is a valid ZIP archive with the expected app bundle.
- [ ] Verify bundle ID, version, executable, architectures, and resources.
- [ ] Verify no Apple distribution certificate or provisioning profile is required by the unsigned workflow.
- [ ] Upload unsigned IPA as a versioned Actions artifact.
- [ ] Include commit SHA, branch, Godot version, and build configuration in artifact metadata.
- [ ] Keep iOS failures isolated from Android export.
- [ ] Document unsigned IPA versus device-installable signed IPA.
- [ ] Test on a physical iPhone using an authorized installation/signing workflow.
- [ ] Verify touch, safe areas, audio interruptions, background/resume, saves, and offline play.
- [ ] Confirm exported app launches without editor-only resources.

## Phase 18: GitHub Actions and release automation

- [ ] Keep Android and iOS manual build workflows separate.
- [ ] Use workflow_dispatch inputs with validation.
- [ ] Add CI workflow for import, lint, tests, and project validation.
- [ ] Pin third-party Actions to reviewed versions or immutable commit SHAs.
- [ ] Use least-privilege workflow permissions.
- [ ] Do not store signing keys or secrets in unsigned workflows.
- [ ] Cache Godot import data and export templates safely.
- [ ] Key caches by Godot version, platform, and relevant configuration.
- [ ] Fail clearly when export templates or SDK components are missing.
- [ ] Add timeouts for stuck builds.
- [ ] Upload logs and test reports when builds fail.
- [ ] Use predictable artifact names and retention settings.
- [ ] Ensure parallel platform workflows cannot overwrite artifacts.
- [ ] Add a combined manual workflow only if it safely invokes independent platform builds.
- [ ] Add release packaging for validated artifacts without silently signing them.
- [ ] Document artifact download and inspection.
- [ ] Verify workflows from a clean branch and clean runner.
- [ ] Test manual dispatch inputs, invalid input, and failure reporting.
- [ ] Keep unsigned build workflows independent from future signed release workflows.

## Phase 19: Device compatibility and manual QA

- [ ] Create device matrix for minimum-supported and recommended iPhones.
- [ ] Create device matrix for low-, mid-, and high-range Android devices.
- [ ] Test cold boot, warm boot, and first-run asset import.
- [ ] Test gameplay in airplane mode.
- [ ] Test gameplay after network loss and restoration.
- [ ] Test backgrounding during gameplay, reload, pause, and save.
- [ ] Test low battery and thermal warning behavior.
- [ ] Test audio route changes, headphones, Bluetooth, and interruptions.
- [ ] Test orientation locking and safe areas.
- [ ] Test notches, gesture bars, and tablet layouts.
- [ ] Test long sessions and repeated mission restarts.
- [ ] Test storage nearly full and save-write failures.
- [ ] Test clean install, update install, and app data retention.
- [ ] Test low-memory termination and save recovery.
- [ ] Record FPS, frame pacing, memory, and thermal observations per device.
- [ ] Track defects with device, OS, steps, expected behavior, and actual behavior.

## Phase 20: Security, privacy, and release readiness

- [ ] Audit dependencies and imported assets for licensing and known vulnerabilities.
- [ ] Ensure credentials, signing keys, tokens, and private config are never committed.
- [ ] Validate local save files before parsing.
- [ ] Avoid unsafe deserialization of untrusted user files.
- [ ] Validate imported asset paths and reject path traversal.
- [ ] Document local data storage and deletion.
- [ ] Avoid collecting personal data for offline gameplay.
- [ ] Review privacy policy requirements if online services or telemetry are introduced.
- [ ] Add crash reporting only after consent and privacy review.
- [ ] Add release checklist for version, changelog, export validation, and device smoke tests.
- [ ] Verify all distributable assets are appropriately licensed.
- [ ] Label unsigned APK and IPA as unsigned test artifacts.
- [ ] Do not claim store readiness until signing, compliance, and store requirements are met.

## Phase 21: Future content and expansion

- [ ] Add maps with distinct combat layouts.
- [ ] Add shotgun, SMG, sniper rifle, and sidearm weapon families.
- [ ] Add weapon attachments and balanced upgrade paths.
- [ ] Add enemy archetypes and boss encounters.
- [ ] Add campaign chapters and mission variety.
- [ ] Add challenge modes and replay modifiers.
- [ ] Add training range for weapon and control practice.
- [ ] Add local achievements and statistics.
- [ ] Add cosmetic customization that preserves gameplay readability.
- [ ] Evaluate optional LAN co-op or versus after offline campaign stability.
- [ ] Evaluate cloud saves only as optional enhancement; local saves remain authoritative offline.
- [ ] Evaluate mod support only after secure asset loading and validation are designed.

## Definition of done

- [ ] Implementation is committed and reviewed.
- [ ] Feature works in a clean Godot project import.
- [ ] No new parser errors, runtime errors, or unhandled warnings are introduced.
- [ ] Automated tests cover critical behavior and pass.
- [ ] Offline features work with no network connection.
- [ ] Mobile touch controls work on supported form factors where applicable.
- [ ] Performance remains within documented device budgets.
- [ ] Save/load and lifecycle behavior are correct where applicable.
- [ ] Documentation and this checklist reflect actual implementation.
- [ ] No task is marked complete merely because code was written; it must be verified.

## Current status

- [x] Initial Godot project scaffold committed on shooter-prototype.
- [x] Procedural prototype arena, player, enemy, HUD, rifle firing/reload, and wave loop added.
- [ ] Prototype has not yet been verified by a Godot runtime/editor test in this workflow.
- [ ] Android unsigned APK workflow not implemented.
- [ ] iOS unsigned IPA workflow not implemented.
- [ ] Offline save/progression system not implemented.
- [ ] Full offline campaign not implemented.
- [ ] LAN multiplayer not implemented.
