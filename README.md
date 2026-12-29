# Tag Online

It's Tag, Online!

A multiplayer platforming game inspired by the original [Tag](https://www.weloplay.com/) game by WeLoPlay. Players compete in a platform-based arena, passing the role of "IT" by tagging one another while avoiding being the player holding IT when time runs out.

The project is being developed in **Godot 4.8**, with the goal of supporting local multiplayer and eventually online cross-platform play.

## Gameplay

- Supports 2–4 players.
- One player starts each round as IT.
- Touch another player to transfer IT.
- Players can jump and navigate a multi-level arena.
- Bounce pads launch players into the air.
- Paired teleporters move players between predefined locations.
- The player who is IT when the match timer expires loses.

## Controls

Each player has independent keyboard controls.

| Player | Move Left | Move Right | Jump |
|---|---|---|---|
| Player 1 | A | D | W |
| Player 2 | ← | → | ↑ |
| Player 3 | J | L | I |
| Player 4 | F | H | T |

## Current Features

### Player Movement
- Player movement, acceleration, and animations.
- Coyote time and jump input buffering.
- Separate ground and air acceleration and deceleration.
- Slope movement with floor snapping and visual character rotation.
- Four playable character colors.

### Tagging and Multiplayer
- Multiplayer player spawning.
- IT indicator and tag transfer system.
- Pairwise overlap protection to prevent repeated tagging between the same two players while they remain in contact.

### Arena and Interactions
- Initial grassy arena layout with platforms, background, and boundaries.
- Bounce pads with physical side collisions and animated bounce effects.
- Paired teleporters with animated player transitions, rotating portal visuals, sound effects, and cooldown-based respawning.
- Dynamic camera framing with a player dead zone and screen-relative margins.

### Match System
- Match lifecycle management with waiting, countdown, playing, and finished states.
- Pre-match countdown and live match timer.
- Round-end screen identifying the losing player.
- Rematch functionality that reloads the arena and starts a fresh match.

### Menus and Setup
- Main menu with initial navigation for local play.
- Local match setup screen with map and player-count selection.
- Match duration selection screen (60, 120, or 180 seconds).

## Planned Features

### Menus and Match Configuration
- Complete menu navigation and match configuration.
- Connect map, player-count, and match-duration selections to gameplay.
- Controls reminder screen before starting a match.
- Functional game settings.

### Online Multiplayer
- Create and join private online lobbies with shareable codes, player readiness, and host-controlled settings.
- Local-online multiplayer, allowing multiple players on one device to join an online lobby.
- Flexible control selection for a solo player on an online device.
- Friends list and direct lobby invitations.

### Arenas and Gameplay
- Winter and Egypt themed playable arenas.
- Optional buffs and additional gameplay effects.

### Polish and Platform Support
- Additional sound effects and visual polish.
- Android touchscreen controls.
- Online multiplayer with PC and Android support.

## Assets and Credits

Character assets by [Kenney](https://kenney.nl/). Kenney's assets are released under the CC0 license.

## Development

This project is built with [Godot Engine](https://godotengine.org/).

The game is currently in development. Features listed under **Planned Features** are not yet implemented.