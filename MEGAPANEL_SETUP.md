# MegaPanel setup

1. Put `script.lua` in `StarterPlayer > StarterPlayerScripts` as a **LocalScript**.
2. Put `MegaPanelAppearanceStore.server.lua` in `ServerScriptService` as a **Script**.
3. For DataStore saves while testing in Studio, publish the experience and enable **Game Settings > Security > Enable Studio Access to API Services**.
4. Test with **Play** so Roblox starts a client and server.

## Training targets

The aim feature targets training NPCs only. It does not aim at player characters. Either put NPC models under `Workspace/AimTrainingTargets`, or tag each model with `AimTrainingTarget` using CollectionService. Each model needs a living `Humanoid` and a `Head` BasePart. Targets must be visible, on screen, inside the configured FOV radius, and within 1500 studs.

Auto Shoot also requires an equipped Tool and only activates it while the mouse is over one of those training NPCs.

## ESP and noclip

ESP highlights other player characters and training NPCs currently replicated to the client. With StreamingEnabled, characters outside the client's streamed area cannot be highlighted.

Noclip is server-authorized for Studio tests. In a published experience, trusted server code must set `player:SetAttribute("MegaPanelTester", true)` for allowed testers. Client-only collision changes can be reverted by the game server.

Appearance settings are stored by the server under each player's UserId. If DataStore access is disabled or fails, the panel reports the problem in Output and keeps the appearance only for the current client session.
