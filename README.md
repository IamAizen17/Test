# Breachpoint

Breachpoint is a mobile-first 3D first-person shooter prototype built with Godot 4. The project targets iOS and Android and also supports keyboard and mouse during desktop development.

## Current prototype

- First-person movement, jumping, mouse look and touch look.
- Visible touch joystick, touch aiming, and on-screen fire, reload and jump controls.
- Hitscan rifle with a 12-round magazine, reserve ammunition and reload timing.
- Enemy AI that pursues the player and attacks at close range.
- Increasing survival waves with enemy health and player health.
- A 3D arena with cover, collision, directional lighting and a procedural sky.
- A visible first-person rifle model, generated from procedural meshes.
- All prototype geometry is generated from Godot primitives, so no external asset downloads are required.

## Run

1. Install Godot 4.4 or newer.
2. Open this repository in Godot using the project.godot file.
3. Run the main scene.

Desktop: WASD to move, mouse to aim and fire, Space to jump, R to reload, Escape to release or capture the mouse.

Mobile: use the left side of the screen to move, drag the right side to aim, and use the FIRE and RELOAD buttons. The game is designed for landscape orientation.

## Validation

GitHub Actions runs a headless Godot import and a scene smoke test on pushes to the prototype branch and pull requests targeting main.

## Project layout

- scenes/: main, player and enemy scenes.
- scripts/: world setup, player controller, enemy AI and HUD.
- project.godot: engine and renderer configuration.

## Next milestones

1. Replace primitive geometry with original environment, weapon and character assets.
2. Add weapon switching, recoil, impact effects, audio and enemy hit reactions.
3. Add menus, settings, save data and a mission-based campaign.
4. Add platform export presets and device performance profiling.

This is an early playable foundation. It does not yet include production character models, sound, networking, or signed mobile packages.
