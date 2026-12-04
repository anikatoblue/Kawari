required_rank = GM_RANK_DEBUG
command_sender = "[giveitems] "

-- Gives one of each listed item ID, e.g. a whole gear set:
-- !giveitems 51006 49710 49711
function onCommand(player, args, name)
    if #args == 0 then
        printf(player, "Usage: !giveitems <item id> [item id ...]")
        return
    end

    local given = 0
    for _, arg in ipairs(args) do
        local id = tonumber(arg)
        if id then
            player:add_item(id, 1)
            given = given + 1
        else
            printf(player, "Skipping invalid item id: %s", arg)
        end
    end

    printf(player, "Added %s items to your inventory.", given)
end
