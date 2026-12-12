required_rank = GM_RANK_DEBUG
command_sender = "[cutscene] "

-- Queues any cutscene from the Cutscene sheet, by row, for the Unending Journey: open the book in an inn room and close
-- its menu (or pick anything), and it plays this cutscene instead. The book's menu loads replay data the client needs;
-- playing the replay scene without it crashes the client. !cutscene 0 clears it.
-- !cutscene <id>

function onCommand(player, args, name)
    local id = tonumber(args[1])
    if id == nil or id < 0 then
        printf(player, "Usage: !cutscene <Cutscene sheet row> (0 to clear)")
        return
    end

    player:set_pending_cutscene(math.floor(id))
    if id == 0 then
        printf(player, "Cleared the queued cutscene.")
    else
        printf(player, "Cutscene %s queued: open the Unending Journey in an inn room and close its menu to play it.", math.floor(id))
    end
end
