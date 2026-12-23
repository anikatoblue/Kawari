required_rank = GM_RANK_DEBUG
command_sender = "[layerset] "

function onCommand(player, args, name)
    local zone = player.zone
    local current = zone.layer_set
    local all = {}  -- Everything in the LVB, including sets meant for duties and cutscenes
    local own = {}  -- Only the ones for this territory
    local current_index = nil

    for _, v in ipairs(zone.layer_sets) do
        all[v.id] = true
        if v.territory == zone.id then
            table.insert(own, v.id)
            if v.id == current then
                current_index = #own
            end
        end
    end

    local id = tonumber(args[1])
    if #own > 0 and args[1] == "next" then
        id = own[(current_index or 0) % #own + 1]
    elseif #own > 0 and args[1] == "prev" then
        id = own[((current_index or 1) - 2) % #own + 1]
    elseif own[id] ~= nil then
        id = own[id] -- IDs are much larger than the amount of sets, so this can only be a number from our list
    end

    if id == nil or (id ~= 0 and not all[id]) then
        local entries = {}
        for i, v in ipairs(own) do
            table.insert(entries, i..": "..v..(i == current_index and " (current)" or ""))
        end
        player:send_message(command_sender.."Usage: !layerset <next/prev/number/id>, 0 for the default.\n"..#own.." in this zone: "..table.concat(entries, ", "))
        return
    end

    local builder = WarpBuilder()
    builder:to_territory_type(zone.id)
    builder:with_position(player.position)
    builder:with_rotation(player.rotation)
    builder:with_layer_set(id)

    player:warp(builder)
    printf(player, "Changing layer set to %s.", id)
end
