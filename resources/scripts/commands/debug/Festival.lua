-- A list of festival ids can be found in resources/data/festivals.yml, or with !festival list.
required_rank = GM_RANK_DEBUG
command_sender = "[festival] "

local USAGE <const> = "\nUsage: !festival <id1> <id2> <id3> <id4>, !festival <next/prev> or !festival list <text>\nAdd a phase with <id>:<phase>, for example 256:3."
local MAX_LISTED <const> = 30
local LINES_PER_MESSAGE <const> = 10

-- Lists the festivals in this zone, with the newest ones first
local function listFestivals(player, filter)
    local lines = {}
    local group = nil
    local function finishGroup()
        if group ~= nil and string.find(string.lower(group.name), filter, 1, true) then
            local phases = group.first == group.last and "phase "..group.first or "phases "..group.first.."-"..group.last
            if group.last == 0 then
                phases = "no phases"
            end
            table.insert(lines, 1, group.id..": "..group.name.." ("..phases..")")
        end
    end

    for _, v in ipairs(player.zone.festivals) do
        if group == nil or group.id ~= v.id then
            finishGroup()
            group = { id = v.id, name = v.name or "Unnamed", first = v.phase }
        end
        group.last = v.phase
    end
    finishGroup()

    printf(player, "%s festivals found in this zone.", #lines)
    for i = 1, math.min(#lines, MAX_LISTED), LINES_PER_MESSAGE do
        player:send_message(table.concat(lines, "\n", i, math.min(i + LINES_PER_MESSAGE - 1, #lines, MAX_LISTED)))
    end
    if #lines > MAX_LISTED then
        printf(player, "%s older ones aren't shown, search for them with !festival list <text>.", #lines - MAX_LISTED)
    end
end

-- Finds the festival that's before or after the current one
local function stepFestival(zone, step)
    local all = zone.festivals
    local phases = {}
    for _, v in ipairs(all) do
        if v.id == zone.festival_id then
            table.insert(phases, v)
        end
    end

    local options = #phases > 1 and phases or all
    if #options == 0 then
        return nil
    end

    local current = step > 0 and 0 or 1
    for i, v in ipairs(options) do
        if v.id == zone.festival_id and v.phase == zone.festival_phase then
            current = i
        end
    end

    return options[(current - 1 + step) % #options + 1]
end

function onCommand(player, args, name)
    if args[1] == "list" then
        listFestivals(player, string.lower(table.concat(args, " ", 2)))
        return
    end

    if args[1] == "next" or args[1] == "prev" then
        local festival = stepFestival(player.zone, args[1] == "next" and 1 or -1)
        if festival == nil then
            printf(player, "There are no festivals in this zone.")
            return
        end

        player:set_festival(festival.id + festival.phase * 65536, 0, 0, 0)
        printf(player, "Festival changed to %s:%s, %s.", festival.id, festival.phase, festival.name or "Unnamed")
        return
    end

    local festivals = {}
    for i = 1, 4 do
        local id, phase = string.match(args[i] or "0", "^(%d+):?(%d*)$")
        if id == nil or args[1] == nil then
            printf(player, "Error parsing festivals!"..USAGE)
            return
        end

        -- The client expects the phase in the upper 16 bits
        festivals[i] = tonumber(id) + (tonumber(phase) or 0) * 65536
    end

    player:set_festival(festivals[1], festivals[2], festivals[3], festivals[4])
    printf(player, "Festival(s) changed to %s, %s, %s and %s.", args[1], args[2] or 0, args[3] or 0, args[4] or 0)
end
