# The-Night-Just-Begins
## Work in progress


Mod for cyberpunk that interacts with it's environment

## Reputation:

For now your reputation can be increased by completing minor activities and decreased by killing or taking down NCPD NPCs.

You can also use this command in Cyber Engine Tweaks(CET) to modify your reputation:

local player = Game.GetPlayer()player:SetNCPDReputation(value)print("Player reputation is now:",player:GetNCPDReputation())


### What reputation does exactly:

If the number is above or equals 50, then if you approach a NCPD patrol, they won't react to you unless you start attacking.
If the number is below 50, then vanilla cyberpunk detection system will initiate.
If the number is below or equals -50, then each NCPD NPC will be hostile towards you.
