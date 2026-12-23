# Debug Commands

These special debug commands start with `!` and are custom to Kawari.

| Usage | Details|
| --- | --- |
| `!acs <category> <param1 (optional)> <param2 (optional)> <param3 (optional)> <param4 (optional)>` | Send an ActorControlSelf to the player. |
| `!ai_disable` | Disables AI for enemies in the current area. |
| `!condition <name>` | Forcefully sets a condition, see `condition.rs` for what is supported. |
| `!cf <id>` | Joins the Content Finder ID specified as if you'd queued. |
| `!classjob <id>` | Unlocks said class/job at level 1, and gives you a job crystal (if applicable). |
| `!cutscene <id>` | Queues any cutscene by its row in the Cutscene Excel sheet: open the Unending Journey in an inn room and close its menu (or pick anything) to play it instead. `0` clears it. |
| `!clearconditions` | Forcefully clears all conditions set on your character. |
| `!emptypacket <opcode> <size>` | Sends an empty IPC packet with a given opcode and size. |
| `!equip <name>` | Forcefully equip an item, useful for bypassing class/job and other client restrictions. This will *overwrite* any item in that slot! |
| `!fate <id>` | Starts this FATE. |
| `!fateinfo` | Tells you information about the FATE you're standing in. |
| `!fatecomplete`| Completes the FATE that you're standing in. |
| `!festival <id1> <id2> <id3> <id4>` | Sets the festival in the current zone. Multiple festivals can be set together to create interesting effects. Use `<id>:<phase>` to set a phase, for example `256:3`, or `0` to turn it off. |
| `!festival <next/prev>` | Goes to the next or previous phase of the current festival. If it only has one phase, goes to the next or previous festival in the zone. |
| `!festival list <text (optional)>` | Lists the festivals that have scenery in the current zone. |
| `!finishevent` | Forcefully finishes the current event, useful if the script has an error and you're stuck talking to something. |
| `!giveitems <id> [id ...]` | Gives you one of each listed item ID, e.g. a whole gear set in one line. |
| `!alljobs [level]` | Unlocks every class and job at the given level (default 100), with the missing soul crystals and a level 1 weapon for each class/job that was still locked. Safe to run again. |
| `!gate <id>` | Spawns a non-functional debug GATE. |
| `!isle <next/prev/number>` | Cycles through the story versions of the Unmoored Isle, or lists them when used without an argument. |
| `!item <name>` | Gives you an item matching by name. |
| `!itemlevel <level>` | Temporarily set your own item level. |
| `!layerset <next/prev/number/id>` | Reloads the current zone with another layer set from its LVB, which is how some zones change during the story. Lists them when used without an argument, and `0` goes back to the default one. |
| `!mapeffect <state> <timeline_id> <index>` | Sets the map effect at index to a new state. |
| `!sgobj <layout id> [timeline ...]` | Plays timelines (1-16, as listed in the SGB; none to reset) on a SharedGroup in the zone layout, such as a gate, by binding an invisible stand-in EventObj to it. The object spawns at your position, so stay near it. |
| `!mount <id/name>` | Allows you to mount in any zone, on the specified mount ID/name. |
| `!monies` | Give a unreasonable amount of some currencies. |
| `!nudge <distance> <up/down (optional)>` | Teleport forward, back, up or down `distance` yalms. Specifying up or down will move the player up or down instead of forward or back. |
| `!ofbg <id> <phase (optional)>` | Sets the background scenery to the given `id` during Ocean Fishing content. For a list of ids, refer to the `IKDSpot` Excel sheet. Changing `phase` doesn't seem to do much, but you can try it out here. |
| `!reload` | Reloads `Global.lua` that is normally only loaded once at start-up. |
| `!unlockbuddyequip <id>` | Unlocks the specified BuddyEquip (Companion Barding) ID. |
| `!unlockcontent <id/all>` | Unlocks the specified instanced content. The ID to use is from the InstanceContent Excel sheet. |
| `!settime <hh:mm>` | Moves your clock forward to this Eorzean time, for example `18:30`. Time keeps passing normally after that, and only you see it. `0` goes back to the normal time. |
| `!shortcut <id>` | Teleports to a content shortcut defined in the Lua script. |
| `!skipintro` | Teleports you to Limsa, unlocks all features and completes all quests. |
| `!spawnmonster <id> <model (optional)>` | Spawn a monster for debugging, from the BNpcBase Excel sheet. Specifying a model shows it with that row of the ModelChara Excel sheet instead of its own. |
| `!spectator` | Switches you to the specator camera, which can fly everywhere but still responds to collision. There's currently no way to toggle it back off. |
| `!strikingdummy` | Summons a striking dummy at your location. |
| `!togglemount <id/all>` | Toggles the unlock status of the specified mount ID, or unlocks every mount with `all`. |
| `!toggleglassesstyle <id>` | Toggles the unlock status of the specified GlassesStyle ID. |
| `!toggleornament <id>` | Toggles the unlock status of the specified ornament ID. |
| `!togglechocobotaxistand <id>` | Toggles the unlock status of the specified ChocoboTaxiStand ID. |
| `!togglecaughtfish <id>` | Toggles the caught status of the specified fish ID. |
| `!togglecaughtspearfish <id>` | Toggles the caught status of the specified fish ID (for Spearfishing). |
| `!toggletripletriadcard <id>` | Toggles the unlock status of the specified Triple Triad Card ID. |
| `!toggleadventure <id>` | Toggles the unlock status of the specified Adventure (Sightseeing) ID. |
| `!toggleminion <id>` | Toggles the unlock status of the specified minion ID. |
| `!toggleaethercurrent <id>` | Toggles the unlock status of the specified Aether Current ID. |
| `!toggleaethercurrentcompflgset <id>` | Toggles the unlock status of the specified AetherCurrentCompFlgSet ID. |
| `!toggleallcutscene` | Marks all cutscenes as seen. |
| `!yell <id>` | Sends a debug NpcYell. |
| `!path <id> <path id>` | Sends a particular NPC to follow a path. Not very useful. |
| `!target` | Prints your currently targeted actor. |
| `!treasurehunt` | Spawns a debug treasure hunt at your location. |
| `!leve <id>` | Begins a debug levequest at your location. |
| `!complete_duty` | Forcefully completes the current duty and makes the exit visible. |
| `!aoetest <id>` | Spawns the AoE tester with a given action ID. |
| `!delhouse` | Unconditionally deletes your personal estate from the database for testing purposes. |

## Running commands from outside the game

The admin server can run a command as an online character, exactly as if they had typed it in chat (the same rank
checks apply, and replies go to their chat log):

```
curl --data-urlencode "character=Firstname Lastname" --data-urlencode "command=!alljobs" http://admin.ffxiv.localhost:21057/run_command
```

Nothing happens if the character is offline; the world server logs a warning instead.
