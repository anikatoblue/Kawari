-- Salvage crew member, on the Unmoored Isle while it's being towed (territory 1365)

-- Scenes
SCENE_00000 = 00000 -- Dialogue, the client picks the lines that match the festival phase

function onTalk(target, player)
    player:play_scene(SCENE_00000, HIDE_HOTBAR, {})
end

function onReturn(scene, results, player)
    player:finish_event()
end
