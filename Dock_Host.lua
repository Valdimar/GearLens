--[[
	Dock_Host.lua (GearLens 1.2, hover box 1.3, title gap 1.7)

	Lets other addons' windows snap to the GearLens panel and move with it (Attainment first; any addon can use it).

	Windower addons can't see each other, so they talk with commands, the same way you'd type them:
	  * A window that wants to dock sends   //gl dock hello <its command>      (e.g. "gl dock hello att")
	    and                                 //gl dock bye <its command>        when it stops caring.
	  * GearLens then sends that command    //<cmd> dock host gearlens <x> <y> <w> <h> <shown>
	    every time the panel moves, changes size, hides or shows, once straight away, and every 5 seconds. x / y / w / h are the
	    panel's edges in window pixels (what Windower's mouse events give), so scales don't matter. shown is 1 or 0.

	  * (1.3) It also sends                 //<cmd> dock tip gearlens <x> <y> <w> <h>
	    when the hover box opens, moves or closes (all 0 = closed). nui draws each addon in the order it joined,
	    not by z, so a window from an addon that joined later would cover the hover box; it uses this to leave a
	    hole where the box is.

	Nothing is sent until some addon has said hello, so GearLens on its own never sends a command anywhere.

	  * (1.7) A docked window whose frame title sits on the panel's edge sends
	                                        //gl dock cover <its command> <x> <y> <w> <h>
	    (window pixels, all 0 = none), and the panel is drawn with a gap there, so the title isn't covered.
	    The position message ends with "cover,reorder,slot=<n>": what GearLens understands, and its place in nui's
	    draw order. A window only sends these to a GearLens that says so (older ones answer unknown commands in chat).
	  * (1.7) nui draws addons lowest slot first, and an addon that joins takes the lowest free slot. A docked window
	    drawn under the panel can leave nui and send //gl dock reorder <its command>: GearLens leaves and joins
	    again (taking the lower slot), then sends //<cmd> dock reordered gearlens, and the window joins after it,
	    on top. Both blink once.

	(1.6) The windows that said hello are saved in data/dock_followers.lua, so a reload of GearLens (//gl reload,
	//gl ui ...) doesn't lose them: on load each one gets the panel's position straight away and every move after.
	A window restored that way doesn't get the 5-second resend until it says hello again, so if its addon has been
	unloaded meanwhile it isn't sent a command every 5 seconds (Windower would answer each with "unknown command").
	//gl dock clear forgets them all.
	(1.6) While the panel is dragged, moves are sent at most every 3 frames (the last position always goes out), and
	the 5-second resend uses real time (os.time) instead of CPU time (os.clock).
]]

dock_host = {}
local D = dock_host

local followers = {}	-- command name -> true (said hello this load) / 'restored' (1.6: from the file, not yet)
local last_sent = nil	-- the last "x y w h shown" sent
local last_tip = nil	-- (1.3) the last hover box sent
local last_sent_all = nil	-- (1.6) the last position every follower (restored ones too) was sent
local covers = {}		-- (1.7) command -> {x, y, w, h}: a docked window's title over the panel
local next_check = 0
local MOVE_EVERY = 3	-- (1.6) frames between sends while the panel changes
local frames_since = MOVE_EVERY

-- (1.6) the followers survive a reload: data/dock_followers.lua ("return {att = true}")
local FILE = windower.addon_path .. 'data/dock_followers.lua'
local function save_followers()
	local names = {}
	for c in pairs(followers) do names[#names + 1] = string.format('[%q] = true', c) end
	table.sort(names)
	if not windower.dir_exists(windower.addon_path .. 'data') then windower.create_dir(windower.addon_path .. 'data') end
	local f = io.open(FILE, 'w')
	if f then f:write('return {' .. table.concat(names, ', ') .. '}\n') f:close() end
end
local function load_followers()
	local f = io.open(FILE, 'r')
	if not f then return end
	local text = f:read('*all')
	f:close()
	local fn = loadstring(text)
	local ok, t = pcall(fn or function() end)
	if ok and type(t) == 'table' then
		for c in pairs(t) do
			c = tostring(c):lower():gsub('[^%w_]', '')
			if c ~= '' then followers[c] = 'restored' end
		end
	end
end
load_followers()

-- the panel's edges in window pixels, and whether it's on screen
local function rect()
	local bg = sections and sections.background
	if not bg or not settings then return nil end
	local x, y = tonumber(bg.x), tonumber(bg.y)
	local w, h = tonumber(bg.width), tonumber(bg.height)
	if not (x and y and w and h) or w <= 0 or h <= 0 then return nil end
	local shown = windower.ffxi.get_info().logged_in and not display_hidden
	if NUI and nui_ui and not nui_ui.drawing() then shown = false end
	return math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5), shown
end

D.rect = rect	-- (GearLens 1.13) for Nexus (nexus_client.lua)

local function send_all(force)
	if not next(followers) then return end
	local x, y, w, h, shown = rect()
	local msg
	if x then
		-- (1.7) what we understand ('cover', 'reorder') and our place in nui's draw order
		local slot = nui_ui and nui_ui.slot and nui_ui.slot()
		msg = string.format('%d %d %d %d %d cover,reorder,slot=%d', x, y, w, h, shown and 1 or 0, slot or -1)
	else
		msg = '0 0 0 0 0'
	end
	if msg ~= last_sent or force then
		last_sent = msg
		for cmd, how in pairs(followers) do
			-- the heartbeat (force without a change) only goes to windows that said hello this load
			if how == true or not force or msg ~= last_sent_all then
				windower.send_command(cmd .. ' dock host gearlens ' .. msg)
			end
		end
		last_sent_all = msg
	end
	-- (1.3) the hover box, so a window drawn over it (nui draws addons in the order they joined, not by z) can
	-- leave a hole for it: //<cmd> dock tip gearlens <x> <y> <w> <h>, all 0 when it's closed
	local r = nui_ui and nui_ui.tip_rect and nui_ui.tip_rect()
	local tmsg = r and string.format('%d %d %d %d', r[1], r[2], r[3], r[4]) or '0 0 0 0'
	if tmsg ~= last_tip or (force and tmsg ~= '0 0 0 0') then
		local changed = tmsg ~= last_tip
		last_tip = tmsg
		for cmd, how in pairs(followers) do
			if how == true or changed then windower.send_command(cmd .. ' dock tip gearlens ' .. tmsg) end
		end
	end
end

-- every frame (prerender): send when the panel has moved, resized, hidden or shown
function D.tick()
	if not next(followers) then return end
	local t = os.time()	-- (1.6) real seconds (os.clock is CPU time in Windower)
	frames_since = frames_since + 1
	if t >= next_check then
		next_check = t + 5	-- a heartbeat every 5 s, so a window that reloaded (or missed a message) catches up
		frames_since = 0
		send_all(true)
	elseif frames_since >= MOVE_EVERY then	-- (1.6) moves at most every 3 frames; the last one still goes out
		frames_since = 0
		send_all(false)
	end
end

-- //gl dock hello <cmd> / bye <cmd> / (alone) who's docked
function D.command(args)
	local what = args[1] and tostring(args[1]):lower()
	local cmd = args[2] and tostring(args[2]):lower():gsub('[^%w_]', '')
	if what == 'hello' and cmd and cmd ~= '' then
		local new = followers[cmd] == nil
		followers[cmd] = true
		if new then save_followers() end
		last_sent_all = nil
		send_all(true)
	elseif what == 'bye' and cmd and cmd ~= '' then
		if followers[cmd] ~= nil then followers[cmd] = nil; save_followers() end
		D.set_cover(cmd, nil)
	elseif what == 'cover' and cmd and cmd ~= '' then
		-- (1.7) //gl dock cover <cmd> <x> <y> <w> <h>: leave a gap in the panel there (all 0 = none)
		local x, y, w, h = tonumber(args[3]), tonumber(args[4]), tonumber(args[5]), tonumber(args[6])
		D.set_cover(cmd, (x and y and w and h and w > 0 and h > 0) and {x, y, w, h} or nil)
	elseif what == 'reorder' and cmd and cmd ~= '' then
		-- (1.7) //gl dock reorder <cmd>: that window has just left nui; rejoin so it can join after us (on top),
		-- then tell it to come back
		if nui_ui and nui_ui.restart then
			nui_ui.restart(function() windower.send_command(cmd .. ' dock reordered gearlens') end)
		else
			windower.send_command(cmd .. ' dock reordered gearlens')
		end
	elseif what == 'clear' then	-- (1.6)
		followers = {}
		save_followers()
		covers = {}
		if nui_ui and nui_ui.set_cover then nui_ui.set_cover(nil) end
		windower.add_to_chat(207, '[' .. _addon.name .. '] Forgot every docked window (each docks again with its own dock command).')
	else
		local t = {}
		for c, how in pairs(followers) do t[#t + 1] = '//' .. c .. (how == true and '' or ' (from before the last reload)') end
		table.sort(t)
		windower.add_to_chat(207, '[' .. _addon.name .. '] ' .. (#t > 0 and ('Windows docking to GearLens: ' .. table.concat(t, ', ') .. '.')
			or 'No windows are docking to GearLens. Attainment docks with //att dock gearlens.'))
	end
end

-- unloading: tell the followers the panel is gone, so they stay where they are
-- (1.7) the panel takes one cover (the latest); a second docked window's title would need more strips
function D.set_cover(cmd, r)
	covers[cmd] = r
	local use = r
	if not use then for _, c in pairs(covers) do use = c break end end
	if nui_ui and nui_ui.set_cover then nui_ui.set_cover(use) end
end

function D.unload()
	for cmd in pairs(followers) do
		windower.send_command(cmd .. ' dock host gearlens 0 0 0 0 0')
	end
end
