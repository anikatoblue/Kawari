required_rank = GM_RANK_DEBUG
command_sender = "[isle] "

-- The Unmoored Isle changes during the 7.56 main scenario quests. v6e1 (1364) has a layer set for each version,
-- while v6e2 (1365) uses the phases of festival 256. These are in story order.
local QUEST_ISLE <const> = 1364
local TOWED_ISLE <const> = 1365
local ISLE_FESTIVAL <const> = 256

local STATES <const> = {
    { name = "Adrift among small isles",                    territory = QUEST_ISLE, layer_set = 301210 },
    { name = "Solo duty (A Rush of Cold Wind)",             territory = QUEST_ISLE, layer_set = 301209 },
    { name = "Held by the Glaðr",                           territory = QUEST_ISLE, layer_set = 301211 },
    { name = "Towed through the clouds",                    territory = TOWED_ISLE, phase = 1 },
    { name = "Towed, with a camp and Naglfar far away",     territory = TOWED_ISLE, phase = 2 },
    { name = "Towed, with Naglfar close and the big tree",  territory = TOWED_ISLE, phase = 3 },
    { name = "Naglfar close and the big tree, quest area",  territory = QUEST_ISLE, layer_set = 301212 },
}

local function findCurrentState(zone)
    for i, state in ipairs(STATES) do
        if zone.id == state.territory
            and zone.layer_set == (state.layer_set or 0)
            and zone.festival_phase == (state.phase or 0) then
            return i
        end
    end

    return nil
end

function onCommand(player, args, name)
    local zone = player.zone
    local current = findCurrentState(zone)
    local index = tonumber(args[1])

    if args[1] == "next" then
        index = (current or 0) % #STATES + 1
    elseif args[1] == "prev" then
        index = ((current or 1) - 2) % #STATES + 1
    end

    local state = STATES[index]
    if state == nil then
        local message = "Usage: !isle <next/prev/number>"
        for i, v in ipairs(STATES) do
            message = message.."\n"..i..": "..v.name..(i == current and " (current)" or "")
        end
        printf(player, message)
        return
    end

    local builder = WarpBuilder()
    builder:to_territory_type(state.territory)
    if state.layer_set ~= nil then
        builder:with_layer_set(state.layer_set)
    end
    if state.phase ~= nil then
        builder:with_festival(ISLE_FESTIVAL, state.phase)
    end

    -- Stay in place to make the versions easy to compare, unless we'd fall off. The middle of the isle is at 0, 0, 0.
    local pos = player.position
    local on_isle = zone.id == QUEST_ISLE or zone.id == TOWED_ISLE
    if on_isle and pos.x ^ 2 + pos.z ^ 2 < 20 ^ 2 and pos.y > -1 and pos.y < 5 then
        builder:with_position(pos)
        builder:with_rotation(player.rotation)
    end

    player:warp(builder)
    printf(player, "%s/%s: %s", index, #STATES, state.name)
end
