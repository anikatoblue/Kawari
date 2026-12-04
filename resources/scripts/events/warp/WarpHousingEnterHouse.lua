-- Generic warp for housing entrances

-- Scenes
SCENE_GREETING = 00000 -- "Enter the estate hall?"

function onTalk(target, player)
    player:play_scene(SCENE_GREETING, HIDE_HOTBAR, {0})
end

function onReturn(scene, results, player)
    if results[1] == 1 then
        -- Enter the estate hall
        local plot_index = (ARGS2 >> 8) & 0xFF

        local builder = WarpBuilder()
        builder:with_type(WARP_TYPE_NORMAL)
        builder:with_visibility(PLAYER_VISIBILITY_HIDE)
        builder:with_flags(PREPARE_ZONING_FLAG_HIDE_TERRITORY_NAME | PREPARE_ZONING_FLAG_PRESERVE_COMPANION)
        builder:to_house(0) -- TODO: placeholder

        player:warp(builder)
    end
    player:finish_event()
end
