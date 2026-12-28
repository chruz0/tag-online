# Tag Online

It's Tag, Online!

A multiplayer platforming game inspired by the original [Tag](https://www.weloplay.com/) game by WeLoPlay. Players compete in a platform-based arena, passing the role of "IT" by tagging one another while avoiding being the player holding IT when time runs out.

The project is being developed in **Godot 4.8**, with the goal of supporting local multiplayer and eventually online cross-platform play.

## Gameplay (target design)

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

- Player movement, acceleration, and animations.
- Slope movement with floor snapping and visual character rotation.
- Four playable character colors.
- Multiplayer player spawning.
- IT indicator and tag transfer system.
- Pairwise overlap protection to prevent repeated tagging between the same two players while they remain in contact.
- Bounce pads with physical side collisions and animated bounce effects.
- Paired teleporters with temporary player transitions, rotating portal visuals, and cooldown-based respawning.
- Initial grassy arena layout with platforms, background, and boundaries.
- Dynamic camera framing that adjusts zoom to keep players within screen-relative margins.
- Match lifecycle management with waiting, countdown, playing, and finished states.
- Pre-match countdown and live match timer.
- Round-end screen identifying the losing player.
- Rematch functionality that reloads the arena and starts a fresh match.

## Planned Features

- Main menu with options to create a lobby, join a lobby, or play locally.
- Local match setup with player count, map selection, and game settings.
- Private online lobbies with shareable join codes, player readiness, and host-controlled settings.
- Local-online multiplayer, allowing multiple players on one device to join an online lobby.
- Flexible control selection for a solo player on an online device.
- Friends list and direct lobby invitations.
- Winter and Egypt themed arenas.
- Optional buffs, additional movement refinements, and gameplay effects.
- Sound effects and additional visual polish.
- Android touchscreen controls.
- Online multiplayer with PC and Android support.

## Assets and Credits

Character assets by [Kenney](https://kenney.nl/). Kenney's assets are released under the CC0 license.

## Development

This project is built with [Godot Engine](https://godotengine.org/).

The game is currently in development. Features listed under **Planned Features** are not yet implemented.