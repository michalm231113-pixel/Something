# MegaPanel setup

1. Put `script.lua` in `StarterPlayer > StarterPlayerScripts` as a **LocalScript**.
2. Put `MegaPanelAppearanceStore.server.lua` in `ServerScriptService` as a **Script**.
3. For DataStore saves while testing in Studio, publish the experience and enable **Game Settings > Security > Enable Studio Access to API Services**.
4. Test with **Play** so Roblox starts a client and server.

## Player aim assist

The aim assist targets other player characters only while running in Roblox Studio. It does not target NPCs or activate in published servers. Use Studio's **Start Server** test with multiple clients to try it. Targets must be alive, visible, on screen, inside the configured FOV radius, and within 1500 studs.

Auto Shoot remains a training-tool feature for NPCs under `Workspace/AimTrainingTargets` or tagged `AimTrainingTarget`. It also requires an equipped Tool and only activates while the mouse is over one of those NPCs.

## ESP and noclip

ESP highlights other player characters and training NPCs currently replicated to the client. With StreamingEnabled, characters outside the client's streamed area cannot be highlighted.

Noclip is server-authorized for Studio tests. In a published experience, trusted server code must set `player:SetAttribute("MegaPanelTester", true)` for allowed testers. Client-only collision changes can be reverted by the game server.

Appearance settings are stored by the server under each player's UserId. If DataStore access is disabled or fails, the panel reports the problem in Output and keeps the appearance only for the current client session.
