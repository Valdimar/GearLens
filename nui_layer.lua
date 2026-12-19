--[[
	nui_layer.lua (GearLens 1.0)

	Builds the drawing-command text nui.layer() takes: one command per line, fields separated by tabs. Adapted from
	nui's example/layer.lua (github.com/jintawk/nui, BSD 3-Clause). Colours are RRGGBBAA hex strings.
	Text is cleaned first: the game fonts nui draws are ASCII only, and a tab or newline would break the command.
]]
local L = {}
L.__index = L

local fmt, concat = string.format, table.concat

-- whole pixels: the game's art is pixel art, so fractional coordinates blur it
local floor = math.floor
-- (GearLens 1.10) Coordinates are snapped to whole SCREEN pixels, not whole units: with the game's UI scale a unit
-- is often a fraction of pixels (1.6 on a 2560-wide screen with a 1600 UI), and text or an edge that starts partway
-- into a pixel gets smeared over two. L.set_scale(f) gives the screen pixels per unit; nui takes fractional units.
local f = 1
function L.set_scale(v) f = (tonumber(v) and v > 0) and v or 1 end
local function px(n)
	local v = floor(n * f + 0.5) / f
	if v == floor(v) then return fmt('%d', v) end
	return (fmt('%.4f', v):gsub('0+$', ''))
end
L.snap = function(n) return floor(n * f + 0.5) / f end

-- ASCII only, no control characters (anything else shows as ?)
local function clean(s)
	return (tostring(s or ''):gsub('[%c\128-\255]', '?'))
end
L.clean = clean

function L.new() return setmetatable({n = 0}, L) end

function L:add(...)
	self.n = self.n + 1
	self[self.n] = concat({...}, '\t')
	return self
end

-- a window in the game's frame art (the player's window style); active = the brighter "focused" variant
function L:window(x, y, w, h, title, active)
	return self:add('W', px(x), px(y), px(w), px(h), clean(title), active and '1' or '0')
end

-- the game's chat / menu font, 1:1, drawn additively like the game draws it (16 px cell)
function L:text(x, y, s, colour)
	return self:add('T', px(x), px(y), colour or 'FFFFFFFF', clean(s))
end

-- the nameplate serif; size = cap height in pixels, y = top of the capitals
function L:title(x, y, size, s, colour)
	return self:add('H', px(x), px(y), fmt('%g', size), colour or 'FFFFFFFF', clean(s))
end

function L:rect(x0, y0, x1, y1, colour)
	return self:add('R', px(x0), px(y0), px(x1), px(y1), colour)
end

-- the HP / MP / TP gauge; frac 0..1, the fill is tinted
function L:gauge(x, y, w, h, frac, colour)
	if frac < 0 then frac = 0 elseif frac > 1 then frac = 1 end
	return self:add('G', px(x), px(y), px(w), px(h), fmt('%.4f', frac), colour)
end

-- an item icon from the game's item DATs (32 = the game's own cell size); grey = desaturated
function L:icon(x, y, size, item_id, colour, grey)
	return self:add('I', px(x), px(y), px(size), fmt('%d', floor(item_id)), colour or 'FFFFFFFF', grey and '2' or '0')
end

function L:clip(x0, y0, x1, y1) return self:add('C', px(x0), px(y0), px(x1), px(y1)) end
function L:pop() return self:add('c') end

function L:out() return concat(self, '\n', 1, self.n) end

return L
