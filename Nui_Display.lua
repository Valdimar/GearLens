--[[
	Nui_Display.lua (GearLens 1.0)

	Draws GearLens with nui (github.com/jintawk/nui): the panel is a real game window in the window style you picked
	in the game's config, the captions are the game's menu font, the numbers its nameplate serif, capped stats get
	the game's HP/MP-style gauge, and the hover box is a game window with each item's icon.

	nui is compiled into libs/_gearlens.dll (plugin/, see the README). Without the DLL, or when nui can't hook the
	game, GearLens draws the classic cards (Image_processing.lua) and says so in chat. //gl ui text picks the classic
	cards on purpose.

	The cards' data still lives in sections.block[n] (label, value, red, cap), made and updated by Display.lua; in
	nui mode those objects make no Windower images or texts (the global NUI is true). Positions in sections.* stay in
	window pixels (what the mouse events give), so dragging and the hover hit test work as before; nui draws in
	"units" of f window pixels, f = the game's UI scale x //gl scale, so the panel is the size of the game's own windows.
]]

local Lb = require('nui_layer')

nui_ui = {}
local U = nui_ui

NUI = false				-- true while the cards are drawn by nui (Image_processing.lua / Display.lua check it)

local nui = nil			-- the DLL's module
local state = 'off'		-- off (classic cards) | loading (waiting for the hook) | on | failed
local why = nil			-- why it is off / failed
local load_started, retry_at, waiting_said = 0, 0, false
local restart_cb = nil		-- (GearLens 1.7) called once nui is back after U.restart
local initialising = false	-- inside U.init(): options_load() makes the panel object right after
local WAIT_LIMIT = 20	-- seconds to wait for the hook before going back to the classic cards

local f = 1				-- window pixels per unit
local sw, sh = 1920, 1080	-- the screen in units
local metrics = nil
local wt_last, wt_check_at = nil, 0

local PANEL, TIP = 1, 2
-- (GearLens 1.7) a docked window's title can sit on the panel's edge. nui draws each addon in the order it
-- joined, not by z, so the panel could cover it; instead the panel is drawn without that rectangle: the same
-- text in up to four layers, each clipped to a strip around it.
local PIECE_IDS = {PANEL, 3, 4, 5}
local cover = nil			-- {x, y, w, h} in window pixels, or nil
local piece_sent = {}		-- layer id -> the panel text it holds
local place_panel, remove_panel	-- defined below; declared here for U.fallback / U.stop
local plan = nil			-- the panel's layout in units (U.relayout)
local panel_dirty, last_panel = true, nil
local hidden = false
local hover_idx = nil
local tip = nil				-- {idx, lines, icons, mx, my}
local tip_dirty, last_tip = false, nil
local tip_rect = nil		-- (GearLens 1.3) the hover box in window pixels {x, y, w, h}, for docked windows (Dock_Host.lua)

local function say(text) windower.add_to_chat(207, '[' .. _addon.name .. '] ' .. text) end
local function now() return (nui and nui.us and nui.us() or 0) / 1e6 end
local floor = math.floor
local function R(v) return floor(v + 0.5) end

-------------------------------------------------------------------------------------------------------------
-- look (units at scale 1; //gl scale and the game's UI scale enlarge everything together)
-------------------------------------------------------------------------------------------------------------
-- per card size: tile w / h, gap; caption y (top of the capitals) and cap height; number y and cap height; gauge y / h.
-- (GearLens 1.1) Captions are in the serif too: the menu font only comes in one size and ran past the tiles. A
-- caption still too wide for its tile is shrunk to fit (never bigger than cap_px), so the tiles keep their size.
U.sizes = {
	normal = {w = 58, h = 42, gap = 3, cap_y = 4, cap_px = 9, val_y = 19, val_px = 13, g_y = 35, g_h = 5},
	small  = {w = 50, h = 33, gap = 2, cap_y = 3, cap_px = 8, val_y = 16, val_px = 11, g_y = 28, g_h = 4},
}
U.cover_edge = 9	-- (GearLens 1.9) the deepest a docked window's title gap reaches into the panel (units)
U.shadow_colour = '000000B0'	-- (GearLens 1.10) the text shadow: black, about 70% opaque
U.text_margin = 3	-- the least space kept between a caption or number and the tile's sides
U.pad_x, U.pad_top, U.pad_bottom = 9, 12, 9	-- inside the window frame
U.value_colour = 'F2F2F2FF'
U.capped_colour = '7CD97CFF'	-- a gauge that's exactly at its cap
U.gauge_colour = '9AB0CCFF'	-- a gauge under its cap (over it: card_alert red)
U.tile_alpha, U.tile_hover_alpha, U.accent_alpha = '1C', '3C', '90'

-- (GearLens 1.9) a card's value as a number: 256, 17.3, '+18%', '87%' (nil for '--', '34/25', 'true'...)
function card_number(v)
	if type(v) == 'number' then return v end
	if v == nil then return nil end
	local s = tostring(v)
	return tonumber(s) or tonumber(s:match('^%s*%+?(%-?%d+%.?%d*)%s*%%%s*$') or '')
end

local function hex(c, a) return string.format('%02X%02X%02X%s', c[1] or 255, c[2] or 255, c[3] or 255, a or 'FF') end

-------------------------------------------------------------------------------------------------------------
-- measuring text with the game's own widths (metrics()), so centring matches what's drawn
-------------------------------------------------------------------------------------------------------------
local function text_w(s)
	local m = metrics and metrics.moji
	local w = 0
	for i = 1, #s do
		local c = s:byte(i)
		if c < 32 or c > 127 then c = 63 end
		w = w + ((m and m[c - 31]) or 7)
	end
	return w
end

local function title_w(s, size)
	local t = metrics and metrics.title
	if not t or not metrics.title_font then return #s * size * 0.62 end
	local M = t[('M'):byte() - 31]
	local k = size / ((M and M[2] ~= 0) and M[2] or 1)
	local w = 0
	for i = 1, #s do
		local c = s:byte(i)
		if c == 32 then w = w + 4 * k
		else
			if c < 32 or c > 126 then c = 63 end
			local g = t[c - 31]
			w = w + ((g and g[1]) or 0) * k
		end
	end
	return w
end

local function wtitle_w(s)
	local t = metrics and metrics.wtitle
	local w = 0
	for i = 1, #s do
		local c = s:byte(i)
		if c < 32 or c > 126 then c = 63 end
		w = w + ((t and t[c - 31]) or 6)
	end
	return w
end

-------------------------------------------------------------------------------------------------------------
-- starting nui
-------------------------------------------------------------------------------------------------------------
local function load_dll()
	local path = windower.addon_path:gsub('\\', '/') .. 'libs/?.dll;'
	if not package.cpath:find(path, 1, true) then package.cpath = path .. package.cpath end
	local ok, mod = pcall(require, '_gearlens')
	if ok and type(mod) == 'table' then return mod end
	return nil, tostring(mod)
end

-- the coordinate space: units of f window pixels
local function apply_screen()
	if not nui then return end
	local ws = windower.get_windower_settings()
	local xr, yr = ws.x_res or 1920, ws.y_res or 1080
	local uix = ws.ui_x_res or xr
	local s = (layout_current_scale and layout_current_scale()) or 1
	local nf = (uix > 0 and xr / uix or 1) * s
	if nf < 0.25 then nf = 0.25 elseif nf > 4 then nf = 4 end
	f = nf
	Lb.set_scale(f)	-- (GearLens 1.10) snap to whole screen pixels
	nui.screen(xr, yr, true, f)
	sw, sh = xr / f, yr / f
end

local function check_window_style(force)
	if state ~= 'on' or not nui.wtread then return end
	local t = now()
	if not force and t < wt_check_at then return end
	wt_check_at = t + 3
	local ok, wt = pcall(nui.wtread)
	wt = ok and tonumber(wt) or nil
	if wt and wt >= 1 and wt <= 8 and wt ~= wt_last then
		wt_last = wt
		nui.wintype(wt)	-- nui rebuilds every layer in the new style itself
	end
end

local function try_start()
	local ok, msg, retry = nui.start()
	if ok then
		state, why = 'on', nil
		metrics = nui.metrics() or metrics
		apply_screen()
		check_window_style(true)
		panel_dirty, last_panel, last_tip = true, nil, nil
		piece_sent = {}
		if waiting_said then say('Drawing with the game\'s windows now.') end
		if U.relayout then U.relayout() end
		if restart_cb then local cb = restart_cb; restart_cb = nil; cb() end
		return
	end
	if retry and now() - load_started < WAIT_LIMIT then
		state = 'loading'
		retry_at = now() + (tonumber(retry) or 500) / 1000
		if not waiting_said and now() - load_started > 5 then
			say('Waiting for the game\'s renderer before drawing (' .. tostring(msg) .. ').')
			waiting_said = true
		end
		return
	end
	U.fallback(retry and ('nui could not find the game\'s renderer: ' .. tostring(msg)) or tostring(msg))
end

-- Called from options_load() once the character's settings are loaded, before any card is made.
function U.init()
	local pref = settings and settings.display and tostring(settings.display.ui or 'nui'):lower()
	if pref == 'text' then
		state, why, NUI = 'off', 'you picked the classic cards (//gl ui nui switches back)', false
		return
	end
	local mod, err = load_dll()
	if not mod then
		state, why, NUI = 'off', 'libs/_gearlens.dll did not load (' .. tostring(err):gsub('\n.*', '') .. ')', false
		say('libs/_gearlens.dll is missing or did not load, so the classic cards are drawn. The README says how to build it.')
		return
	end
	nui = mod
	NUI = true
	load_started = now()
	metrics = nil
	initialising = true
	try_start()
	initialising = false
end

-- nui can't draw: back to the classic cards (Windower images and texts), made fresh on the next update.
function U.fallback(reason)
	if nui then remove_panel(); pcall(nui.layer, TIP); pcall(nui.stop) end
	state, why = 'failed', reason
	NUI = false
	sections.block = {}
	sections.background = nil
	if settings and ImageBlock and not initialising then sections.background = ImageBlock.New(0, 'background', '') end
	say('Drawing the classic cards: ' .. tostring(reason) .. '. //gl ui says more.')
	-- (GearLens 1.9) a docked window waiting for us to rejoin (U.restart) must still be told to come back
	if restart_cb then local cb = restart_cb; restart_cb = nil; pcall(cb) end
end

function U.stop()
	if nui and state == 'on' then remove_panel(); pcall(nui.layer, TIP); pcall(nui.stop) end
	state = (state == 'on' or state == 'loading') and 'off' or state
end

function U.active() return NUI end
function U.module() return state == 'on' and nui or nil end	-- (GearLens 1.13) for Nexus (nexus_client.lua)
function U.drawing() return state == 'on' end
function U.dirty() panel_dirty = true end
function U.f() return f end

-- (GearLens 1.7) this addon's place in nui's draw order (addons are drawn lowest slot first), or nil
function U.slot()
	if state ~= 'on' or not nui then return nil end
	local ok, st = pcall(nui.status)
	return ok and type(st) == 'table' and tonumber(st.slot) or nil
end

-- (GearLens 1.9) every addon on nui in draw order, bottom to top, from nui's status line
-- ("live at 0040A1B2; 2 clients: gearlens r1 (drives), attainment r1"); nil when not drawing
function U.draw_order()
	if not nui then return nil end
	local ok, st = pcall(nui.status)
	if not ok or type(st) ~= 'table' or type(st.describe) ~= 'string' then return nil end
	local list = st.describe:match('clients: (.*)$')
	if not list then return nil end
	local names = {}
	for item in list:gmatch('[^,]+') do
		local name = item:match('^%s*(%S+)')
		if name then names[#names + 1] = name end
	end
	return names
end

-- (GearLens 1.7) leave nui and join again, taking the lowest free slot, so a docked window that left just before
-- (Attainment) joins after us and is drawn on top. cb() runs once we're drawing again.
function U.restart(cb)
	-- (GearLens 1.9) still joining (first load or a rejoin): answer once we're on nui, not now (answering now
	-- would let the window join first, under us again)
	if state == 'loading' then
		local first = restart_cb
		restart_cb = function() if first then first() end; if cb then cb() end end
		return
	end
	if state ~= 'on' or not nui then if cb then cb() end return end
	remove_panel()
	pcall(nui.layer, TIP)
	last_tip, tip_rect = nil, nil
	pcall(nui.stop)
	state, restart_cb = 'loading', cb
	load_started, retry_at = now(), 0
end
function U.tip_rect() return state == 'on' and not hidden and tip_rect or nil end	-- (GearLens 1.3)

-------------------------------------------------------------------------------------------------------------
-- the panel's layout (units, relative to the window's corner). Same rows as the classic cards (layout_rows), so the
-- grouping and //gl columns work the same way.
-------------------------------------------------------------------------------------------------------------
local function size_spec()
	local name = (layout_current_size and layout_current_size()) or 'normal'
	return U.sizes[name] or U.sizes.normal
end

local function panel_title()
	local job = ''
	if player and player.main_job then
		job = '  ' .. tostring(player.main_job) .. (player.sub_job and ('/' .. tostring(player.sub_job)) or '')
	end
	return 'GearLens' .. job
end

-- Places the panel and every card (window pixels) from the plan, with the panel's corner at (x, y).
-- the strips of the panel (local units) not under the cover; {{0, 0, w, h}} when nothing covers it
local function panel_pieces(w, h, px, py)
	if not cover then return {{0, 0, w, h}}, true end
	local cx0, cy0 = cover[1] / f - px, cover[2] / f - py
	local cx1, cy1 = cx0 + cover[3] / f, cy0 + cover[4] / f
	if cx1 <= 0 or cy1 <= 0 or cx0 >= w or cy0 >= h then return {{0, 0, w, h}}, true end
	-- (GearLens 1.9) only a notch in the frame: the gap is kept to a strip along the edge the title sits on, so a
	-- tall cover can't leave a see-through block in the panel (neither window draws inside it)
	if (cy0 + cy1) / 2 >= h / 2 then cy0 = math.max(cy0, h - U.cover_edge)
	else cy1 = math.min(cy1, U.cover_edge) end
	if cy1 <= cy0 then return {{0, 0, w, h}}, true end
	local out = {}
	local my0, my1 = math.max(cy0, 0), math.min(cy1, h)
	if cy0 > 0 then out[#out + 1] = {0, 0, w, cy0} end
	if cy1 < h then out[#out + 1] = {0, cy1, w, h} end
	if cx0 > 0 then out[#out + 1] = {0, my0, cx0, my1} end
	if cx1 < w then out[#out + 1] = {cx1, my0, w, my1} end
	return out, false
end

-- sends the panel text to the layers that need it and places them (window pixels in, units to nui)
function place_panel()
	if not (nui and state == 'on' and last_panel and plan) then return end
	local bg = sections.background
	local px, py = (bg and bg.x or 0) / f, (bg and bg.y or 0) / f
	local pieces, whole = panel_pieces(plan.w, plan.h, px, py)
	for i, id in ipairs(PIECE_IDS) do
		local p = pieces[i]
		if p then
			if piece_sent[id] ~= last_panel then
				local n, err = nui.layer(id, 1, last_panel)
				if not n then say('nui refused the panel: ' .. tostring(err)) return end
				piece_sent[id] = last_panel
			end
			if whole then
				nui.layer_pos(id, px, py)
			else
				nui.layer_pos(id, px, py, floor(p[1]), floor(p[2]), math.ceil(p[3]), math.ceil(p[4]))
			end
		elseif piece_sent[id] then
			nui.layer(id)
			piece_sent[id] = nil
		end
	end
end

function remove_panel()
	if not nui then return end
	for _, id in ipairs(PIECE_IDS) do
		if piece_sent[id] then pcall(nui.layer, id) end
	end
	piece_sent = {}
end

-- (GearLens 1.7) Dock_Host.lua: a docked window's title over the panel, window pixels {x, y, w, h}, or nil
function U.set_cover(r)
	cover = r
	place_panel()
end

function U.place(x, y)
	if not plan then return end
	local bg = sections.background
	if bg then
		bg.x, bg.y = x, y
		bg.width, bg.height = R(plan.w * f), R(plan.h * f)
	end
	for idx, b in pairs(sections.block) do
		local r = plan.blocks[idx]
		if r then
			b.x, b.y = x + R(r.x * f), y + R(r.y * f)
			b.width, b.height = R(r.w * f), R(r.h * f)
		end
	end
	place_panel()
end

-- Lays the cards out again (a card was made or removed, or columns / size / scale changed).
function U.relayout()
	apply_screen()
	local present = {}
	for idx in pairs(sections.block) do present[#present + 1] = idx end
	table.sort(present)
	local S = size_spec()
	local cols = layout_current_columns()
	local rows = layout_rows(present, cols)
	local p = {blocks = {}, S = S}
	local widest = 1
	for r, row in ipairs(rows) do
		if #row > widest then widest = #row end
		for c, idx in ipairs(row) do
			p.blocks[idx] = {x = U.pad_x + (c - 1) * (S.w + S.gap), y = U.pad_top + (r - 1) * (S.h + S.gap), w = S.w, h = S.h}
		end
	end
	local nrows = math.max(1, #rows)
	p.w = 2 * U.pad_x + widest * S.w + (widest - 1) * S.gap
	p.w = math.max(p.w, wtitle_w(panel_title()) + 60)	-- room for the title on the frame
	p.h = U.pad_top + U.pad_bottom + nrows * S.h + (nrows - 1) * S.gap
	plan = p
	panel_dirty = true
	local bg = sections.background
	if bg then U.place(bg.x or 0, bg.y or 0) end
end

-------------------------------------------------------------------------------------------------------------
-- drawing the panel
-------------------------------------------------------------------------------------------------------------
-- (GearLens 1.10) serif text with a soft dark shadow one screen pixel down and right, like the game's own labels,
-- so it stands out from the see-through window. //gl shadow off turns it off. (The menu font is drawn additively,
-- so a shadow can't darken under it; only the serif gets one.)
local function shadow_on()
	return not (settings and settings.display and tostring(settings.display.shadow) == 'false')
end
local function stitle(b, x, y, size, s, colour)
	if shadow_on() then b:title(x + 1 / f, y + 1 / f, size, s, U.shadow_colour) end
	b:title(x, y, size, s, colour)
end

local function draw_card(b, idx, card, r, S)
	local x, y, w, h = r.x, r.y, r.w, r.h
	local cc = (layout_card_caption_color and layout_card_caption_color(idx)) or {200, 200, 200}
	local alert = hex(card_alert or {240, 110, 95})
	-- the tile: a faint wash of the section's colour and a brighter top edge
	b:rect(x, y, x + w, y + h, hex(cc, idx == hover_idx and U.tile_hover_alpha or U.tile_alpha))
	b:rect(x, y, x + w, y + 1, hex(cc, U.accent_alpha))
	local room = w - 2 * U.text_margin
	-- caption in the serif, centred, shrunk if it's too wide for the tile (kept on the same baseline)
	local label = Lb.clean(card.label or '')
	local csize = S.cap_px
	local cw = title_w(label, csize)
	if cw > room and cw > 0 then csize = csize * room / cw; cw = title_w(label, csize) end
	stitle(b, x + (w - cw) / 2, y + S.cap_y + (S.cap_px - csize), csize, label, hex(cc))
	-- the number in the serif, centred, shrunk if it's too wide for the tile
	local v = Lb.clean(card.value == nil and '' or tostring(card.value))
	local size = S.val_px
	local vw = title_w(v, size)
	if vw > room and vw > 0 then size = size * room / vw; vw = title_w(v, size) end
	stitle(b, x + (w - vw) / 2, y + S.val_y + (S.val_px - size), size, v, card.red and alert or U.value_colour)
	-- capped stats: a gauge of how close to the cap (steel under it, green at it, red over it)
	local num, cap = card_number(card.value), tonumber(card.cap)	-- (GearLens 1.9) '+18%' / '87%' too
	if num and cap and cap > 0 then
		local frac = num / cap
		local col = card.red and alert or (frac >= 0.999 and U.capped_colour or U.gauge_colour)
		b:gauge(x + 4, y + S.g_y, w - 8, S.g_h, frac, col)
	end
end

local function build_panel()
	if not plan then U.relayout() end
	local b = Lb.new()
	b:window(0, 0, plan.w, plan.h, panel_title(), false)
	for idx, card in pairs(sections.block) do
		local r = plan.blocks[idx]
		if r then draw_card(b, idx, card, r, plan.S) end
	end
	return b:out()
end

-------------------------------------------------------------------------------------------------------------
-- the hover box: a game window next to the mouse, one line per source, item icons beside the gear
-------------------------------------------------------------------------------------------------------------
local SLOT_NAMES = {main = 'Main', sub = 'Sub', range = 'Range', ammo = 'Ammo', head = 'Head', neck = 'Neck',
	left_ear = 'Ear 1', right_ear = 'Ear 2', body = 'Body', hands = 'Hands', left_ring = 'Ring 1',
	right_ring = 'Ring 2', back = 'Back', waist = 'Waist', legs = 'Legs', feet = 'Feet', buff = 'Buff', job = 'Job'}

-- splits a breakdown line ("left_ring  Chirich Ring +1: Store TP +6") into its column and the rest
local function split_line(l)
	if #l > 11 and l:sub(11, 11) == ' ' and l:sub(1, 10):match('^%S*%s*$') then
		local col = l:sub(1, 10):match('^(%S*)')
		return SLOT_NAMES[col] or col, l:sub(12)
	end
	return nil, l
end

local function build_tip()
	local lines, icons = tip.lines, tip.icons or {}
	local cc = (layout_card_caption_color and layout_card_caption_color(tip.idx)) or {200, 200, 200}
	local LH, PADX, PADT, PADB, HEAD = 16, 10, 11, 9, 13
	local rows, colw, textw, any_icon = {}, 0, 0, false
	for i = 2, #lines do
		if tonumber(icons[i]) and tonumber(icons[i]) > 0 then any_icon = true end
	end
	local IW = any_icon and 19 or 0	-- the icon column (kept for every row so the names line up)
	for i = 2, #lines do
		local col, rest = split_line(lines[i])
		local is_note = rest:sub(1, 1) == '('
		-- (GearLens 1.5) a note is one piece: splitting it at a colon drew half of it but sized the box for all of it
		local name, stats
		if not is_note then name, stats = rest:match('^(.-:)%s(.*)$') end
		local row = {col = col, name = name or rest, stats = name and stats or nil, icon = icons[i],
			note = is_note}
		local w = text_w(row.name) + (row.stats and (5 + text_w(row.stats)) or 0) + (row.note and 0 or IW)
		if col then colw = math.max(colw, text_w(col)) end
		textw = math.max(textw, w)
		rows[#rows + 1] = row
	end
	local head = Lb.clean(lines[1] or '')
	local cx = PADX + (colw > 0 and colw + 8 or 0)
	local w = math.max(cx + textw, title_w(head, HEAD)) + PADX
	local h = PADT + HEAD + 6 + #rows * LH + PADB
	-- next to the mouse, kept on screen (left of / above it when there's no room)
	local mx, my = tip.mx / f, tip.my / f
	local x, y = mx + 18, my + 14
	if x + w > sw then x = math.max(0, mx - w - 12) end
	if y + h > sh then y = math.max(0, sh - h - 4) end
	tip_rect = {R(x * f), R(y * f), R(w * f), R(h * f)}
	local b = Lb.new()
	b:window(x, y, w, h, '', true)
	stitle(b, x + PADX, y + PADT, HEAD, head, hex(cc))
	b:rect(x + PADX, y + PADT + HEAD + 3, x + w - PADX, y + PADT + HEAD + 4, hex(cc, '60'))
	local ty = y + PADT + HEAD + 6
	for _, row in ipairs(rows) do
		if row.col then b:text(x + PADX, ty, row.col, '8CA0B4FF') end
		local tx = x + cx
		if row.icon and tonumber(row.icon) and tonumber(row.icon) > 0 then b:icon(tx, ty, 16, tonumber(row.icon)) end
		if not row.note then tx = tx + IW end
		if row.note then
			b:text(tx, ty, row.name, '9098A0FF')
		else
			b:text(tx, ty, row.name, 'E0E0E0FF')
			if row.stats then b:text(tx + text_w(row.name) + 5, ty, row.stats, hex(cc)) end
		end
		ty = ty + LH
	end
	return b:out()
end

function U.tip_show(idx, lines, icons, mx, my)
	if not lines then U.tip_hide() return end
	tip = {idx = idx, lines = lines, icons = icons, mx = mx, my = my}
	hover_idx = idx
	tip_dirty, panel_dirty = true, true
end

function U.tip_move(mx, my)
	if tip then tip.mx, tip.my = mx, my; tip_dirty = true end
end

function U.tip_hide()
	if tip or hover_idx then panel_dirty = true end
	tip, hover_idx = nil, nil
	tip_dirty = true
end

-------------------------------------------------------------------------------------------------------------
-- every frame (GearLens.lua's prerender): start nui when the hook is there, re-send what changed
-------------------------------------------------------------------------------------------------------------
function U.tick()
	if not NUI or not nui then return end
	if state == 'loading' then
		if now() >= retry_at then try_start() end
		return
	end
	if state ~= 'on' then return end
	check_window_style(false)
	if hidden then return end
	if panel_dirty then
		panel_dirty = false
		local text = build_panel()
		if text ~= last_panel then
			last_panel = text
			place_panel()
		end
	end
	if tip_dirty then
		tip_dirty = false
		if tip then
			local text = build_tip()
			if text ~= last_tip then nui.layer(TIP, 2, text); last_tip = text end
		elseif last_tip then
			nui.layer(TIP); last_tip = nil
		end
		if not tip then tip_rect = nil end
	end
end

-- cutscenes (Extras.lua) and logging out
function U.set_hidden(h)
	if h == hidden then return end
	hidden = h
	if not nui or state ~= 'on' then return end
	if h then
		remove_panel(); nui.layer(TIP)
		last_panel, last_tip, tip, hover_idx, tip_rect = nil, nil, nil, nil, nil
	else
		panel_dirty = true
	end
end

-------------------------------------------------------------------------------------------------------------
-- //gl ui [nui|text]
-------------------------------------------------------------------------------------------------------------
-- (GearLens 1.10) the //gl scale that makes a unit a whole number of screen pixels, closest to `scale` (or the current
-- one); nil when nui isn't drawing. The frame art, gauges and text then line up with the screen's pixels.
function U.crisp_scale(scale)
	local ws = windower.get_windower_settings()
	local xr = ws.x_res or 1920
	local uix = ws.ui_x_res or xr
	local base = (uix > 0) and xr / uix or 1	-- screen pixels per unit at //gl scale 1
	local s = tonumber(scale) or (layout_current_scale and layout_current_scale()) or 1
	local best, best_d = nil, nil
	for n = 1, 8 do
		local cand = n / base
		if cand >= 0.5 - 1e-9 and cand <= 2 + 1e-9 then
			local d = math.abs(cand - s)
			if not best or d < best_d - 1e-9 then best, best_d = cand, d end
		end
	end
	return best, base
end

-- (GearLens 1.10) //gl shadow [on|off]
function U.shadow_command(args)
	local a = args[1] and tostring(args[1]):lower()
	local on
	if a == 'on' or a == 'true' then on = true elseif a == 'off' or a == 'false' then on = false else on = not shadow_on() end
	settings.display.shadow = on and true or false	-- (GearLens 1.14) a boolean: the settings file reads it back as one
	settings:save('all')
	panel_dirty, tip_dirty = true, true
	say('Text shadow ' .. (on and 'on' or 'off') .. '.')
end

function U.command(args)
	local want = args[1] and tostring(args[1]):lower()
	if want == 'text' or want == 'classic' or want == 'nui' or want == 'game' then
		local v = (want == 'nui' or want == 'game') and 'nui' or 'text'
		settings.display.ui = v
		settings:save('all')
		say(v == 'nui' and 'Drawing with the game\'s windows (reloading).' or 'Drawing the classic cards (reloading).')
		windower.send_command('lua r gearlens')
		return
	end
	if state == 'on' then
		say(string.format('Drawing with nui (game windows, style %s, %.2f px per unit).', tostring(wt_last or '?'), f))
	elseif state == 'loading' then
		say('Waiting for the game\'s renderer before drawing with nui.')
	else
		say('Drawing the classic cards: ' .. tostring(why or 'nui is off') .. '.')
	end
	if nui then
		local ok, st = pcall(nui.status)
		if ok and type(st) == 'table' then
			say(string.format('nui %s: %s; hook %s (%s); %s quads in %s batches.', tostring(nui.version and nui.version() or '?'),
				tostring(st.message or '?'), tostring(st.hook_state or '?'), tostring(st.describe or ''),
				tostring(st.quads or 0), tostring(st.batches or 0)))
		end
	end
	-- (GearLens 1.9) which addon is drawn over which
	local order = U.draw_order()
	if order and #order > 0 then
		say('Draw order, bottom to top (a later one is drawn over an earlier one): ' .. table.concat(order, ', ')
			.. (U.slot() and string.format(' (GearLens is in slot %d)', U.slot()) or ''))
	end
	say('//gl ui text: the classic cards. //gl ui nui: the game\'s windows.')
end
