--[[
local utils = require 'mp.utils'
-- from autoload.lua
local function add_files(files)
    local oldcount = mp.get_property_number("playlist-count", 1)
    for i = 1, #files do
        mp.commandv("loadfile", files[i][1], "append")
        mp.commandv("playlist-move", oldcount + i - 1, files[i][2])
    end
end

local function parent_dir(path)
    path = path:gsub("[/\\]+$", "")
    local parent = utils.split_path(path)
    return parent
end
--]]

-- https://github.com/mpv-player/mpv/issues/9767
-- mp.set_property('sub-file-paths', 'sub/' . mp.get_property('filename/no-ext') .. '.srt')
local msg = require 'mp.msg'
mp.add_hook('on_load', 10, function ()
    mp.set_property('sub-file-paths', 'sub')
    --msg.info(mp.get_property('sub-file-paths'))
    --msg.info("hello?")

    --local path = mp.get_property("path", "")
    --msg.info(parent_dir(parent_dir(path)))
    --add_files(parent_dir(parent_dir(path)))
    --mp.commandv("loadfile", parent_dir(parent_dir(path)), "append")
end)

-- ach-raf https://github.com/mpv-player/mpv/issues/2595
-- remove files with blacklisted extensions from playlist
local blacklist = {'rar'}

local temp = {}
for _, ext in pairs(blacklist) do
    temp[ext] = true
end
blacklist = temp

function removeBlacklistedFiles()
    local playlist = mp.get_property_native('playlist')
    for i = #playlist, 1, -1 do
        if blacklist[playlist[i].filename:lower():match('%.(%w+)$')] then
            mp.commandv('playlist-remove', i-1)
        end
    end
end

mp.register_event('start-file', removeBlacklistedFiles)

mp.observe_property('playlist-count', 'native', function (_, count)
    if count == 1 then
        removeBlacklistedFiles()  -- Call the function when there's only one file in the playlist
        return
    end
end)



-- Skip start and end of videos matching regex
local skip_title = "Le chinois en voyage.*"
local skip_start = 20
local skip_end = 11
local skipped_start = false
local skipped_end = false
local function matches_title()
    local title = mp.get_property("media-title", "")
    return title:match(skip_title) ~= nil
end
local function on_file_loaded()
    skipped_start = false
    skipped_end = false
    local position = mp.get_property_number("time-pos")
    if matches_title() and position <= skip_start then
        msg.info("skip start")
        mp.commandv("seek", skip_start, "absolute+exact")
        skipped_start = true
    end
end
local function check_end()
    if not matches_title() then return end
    local duration = mp.get_property_number("duration")
    local position = mp.get_property_number("time-pos")
    if not duration or not position then return end
    if position >= duration - skip_end and not skipped_end then
        msg.info("skip end")
        skipped_end = true
        mp.commandv("seek", duration, "absolute+exact")
    end
end
mp.register_event("file-loaded", on_file_loaded)
mp.add_periodic_timer(1, check_end)
