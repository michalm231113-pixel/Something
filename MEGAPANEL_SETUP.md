# MegaPanel setup

1. Put `script.lua` in `StarterPlayer > StarterPlayerScripts` as a **LocalScript**.
2. Start the experience with **Play**.

The client script does not require `MegaPanelAppearanceStore.server.lua` to start or to use its local appearance settings.

## Appearance settings

Theme, accent, keybind, and visual settings are stored in a LocalPlayer attribute by the LocalScript. This keeps them available during the current client session, including character respawns. A normal Roblox LocalScript cannot write to a DataStore or persist values after the player leaves and rejoins. Cross-session DataStore persistence requires a server Script; it is optional and is not part of the one-LocalScript setup.

## Player list and training targets

The Player Teleport panel builds its list from `Players:GetPlayers()` on the local client. The visual ESP in this version highlights training NPCs only. Either put NPC models under `Workspace/AimTrainingTargets`, or tag each model with `AimTrainingTarget` using CollectionService. Each model needs a living `Humanoid` and a `Head` BasePart.

The aim feature is restricted to training NPCs. It does not target live player characters. Auto Shoot requires an equipped Tool and only activates it while the mouse is over one of those training NPCs.

## Movement and limitations

The client can only inspect characters and NPCs currently replicated to it. With `StreamingEnabled`, distant characters outside the client's streamed area are unavailable.

Noclip changes collision locally when no optional server authorization RemoteFunction is present. A game server can override client-side collision changes, so local-only Noclip is not guaranteed in a published experience.

Anti-AFK is intentionally marked unavailable in this LocalScript because ordinary Roblox LocalScripts do not provide a supported virtual-input API.
