-- Unending journey book

-- Scenes
SCENE_SHOW_MENU       = 00000
SCENE_PLAY_CUTSCENE   = 00001

--[[ Captured from retail, this allows smooth fading in and out on both sides of the cutscene, and it would be a good idea
to see what flags are set that make it different than SET_BASE, but for now this makes the Unending Journey as accurate
as it possibly can be on our end. ]]
UEJ_REPLAY_FLAGS = 0xf8c82efb

-- Set while a cutscene queued by !cutscene plays. The menu doesn't come back after one, so the event ends instead.
played_queued = false

function onTalk(target, player)
    player:play_scene(SCENE_SHOW_MENU, HIDE_HOTBAR, {0})
end

function onReturn(scene, results, player)
    local NO_SCENE <const> = 0
    local decision <const> = results[1]

    -- The !cutscene debug command queued a cutscene: play it whatever was chosen in (or closing) the menu. The menu
    -- has to be shown first, as it loads the replay data the cutscene needs.
    if scene == SCENE_SHOW_MENU and results[1] ~= nil and player.pending_cutscene ~= 0 then
        local id <const> = player.pending_cutscene
        player:set_pending_cutscene(0)
        played_queued = true
        player:play_scene(SCENE_PLAY_CUTSCENE, UEJ_REPLAY_FLAGS, {id, 0, 0, 0, 0})
    -- A failed scene returns no results; treat it like closing the menu, or the two scenes retry each other forever
    elseif scene == SCENE_SHOW_MENU and decision ~= nil and decision ~= NO_SCENE then
        -- TODO: we need to switch the player into viewingcutscene online status (on the Rust side?)
        player:play_scene(SCENE_PLAY_CUTSCENE, UEJ_REPLAY_FLAGS, results)
    elseif scene == SCENE_PLAY_CUTSCENE and not played_queued then
        player:play_scene(SCENE_SHOW_MENU, HIDE_HOTBAR, {1})
    else
        player:finish_event()
    end
end
