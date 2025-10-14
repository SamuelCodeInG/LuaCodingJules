# Hybrid Battleground - Melee Combat System

This repository contains a complete, Rojo-compatible Roblox project for a melee combat system in the style of "Hybrid Battleground" games. It includes a basic M1 combo, four abilities, hitbox-based damage, and a client-server architecture for security and responsiveness.

## Features

- **5-Hit M1 Combo**: A fluid, sequential melee attack combo.
- **4 Abilities**: Key-bound abilities (1, 2, 3, 4) with cooldowns.
- **Animation Driven**: All attacks and abilities are tied to animations for visual feedback.
- **Hitbox-Based Damage**: Uses a simple radius-based check to deal damage.
- **Client-Server Model**: Client handles input and animations for responsiveness, while the server validates actions and damage to prevent exploits.
- **Rojo Compatible**: Organized in a standard Rojo project structure for easy syncing with Roblox Studio.
- **Camera-Relative Attacks**: Player character faces the camera's direction when attacking.
- **Cooldown UI**: A simple UI displays ability cooldowns.

## File Structure

- `default.project.json`: Rojo configuration file.
- `src/ReplicatedStorage/Modules/AnimationManager.lua`: Client-side module to manage and play animations.
- `src/ReplicatedStorage/Remotes/CombatRemotes.lua`: Module defining all `RemoteEvent`s for combat.
- `src/ServerScriptService/CombatHandler.lua`: Server-side script for validating hits, applying damage, and managing cooldowns.
- `src/ServerScriptService/CombatLogic.lua`: A module containing the pure, testable combat logic.
- `src/StarterPlayer/StarterPlayerScripts/CombatClient.client.lua`: Client-side script that handles player input, M1 combo logic, and communication with the server.
- `src/StarterGui/AbilityUI.client.lua`: Client-side script that generates and manages the ability cooldown UI.

## Setup Instructions

1.  **Install Rojo**: If you haven't already, install the [Rojo plugin](https://rojo.space/docs/installation/) for Roblox Studio and the Rojo CLI.
2.  **Clone the Repository**: Clone this repository to your local machine.
3.  **Sync with Rojo**:
    *   Open the command line or terminal.
    *   Navigate to the root directory of the cloned repository.
    *   Run the command `rojo serve`.
4.  **Connect in Roblox Studio**:
    *   Open Roblox Studio and create a new, empty baseplate.
    *   Go to the "Plugins" tab and click the Rojo plugin icon.
    *   Click "Connect". Rojo should now be synced.
5.  **Play and Test**:
    *   All the scripts and folders will be populated in the appropriate services (`ReplicatedStorage`, `ServerScriptService`, etc.).
    *   Press `Play` to test the combat system.

## How It Works

1.  **Input**: The `CombatClient` script detects when the player clicks the left mouse button (M1) or presses ability keys (1-4).
2.  **Client-Side Animation**: For immediate feedback, the client plays the corresponding attack animation and orients the character.
3.  **Server Request**: The client fires a `RemoteEvent` to the `CombatHandler` on the server, requesting to perform the attack.
4.  **Server Validation**: The `CombatHandler` receives the request. It performs validation checks, such as server-side cooldowns, to ensure the request is legitimate.
5.  **Hitbox Detection**: The server script creates a hitbox in front of the attacking player and checks for nearby enemies.
6.  **Damage Application**: If a valid target is found within the hitbox, the server applies damage to that target's `Humanoid`.
7.  **Animation Replication**: The server tells all other clients to play the attack animation for the attacking player, ensuring everyone sees the action.

This setup ensures that the game feels responsive to the player while maintaining server authority over core gameplay mechanics.