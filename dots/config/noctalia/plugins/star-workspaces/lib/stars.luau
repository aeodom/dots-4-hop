--!nonstrict
-- Geometry and SVG for the star workspace indicator. Pure functions: no host calls in here.
--
-- One image holds everything: a diamond (rhombus) capsule and five stars with 3, 4, 5, 6 and 7 points,
-- laid out along the bar's main axis. Noctalia has no polygon control and cannot tint an image, so the
-- colours are baked into the SVG and the widget regenerates it when the palette or the workspace changes.

local M = {}

M.COUNT = 5
M.DEFAULT_RATIO = 3.8   -- diamond length / thickness: longer buys almost no extra star size, only empty tips
M.POINTS = { 3, 4, 5, 6, 7 }

-- inner radius / outer radius. 5 and 6 are the classic pentagram and hexagram; the others are tuned so
-- all five stars carry a similar visual weight.
local RATIO = { [3] = 0.50, [4] = 0.42, [5] = 0.40, [6] = 0.56, [7] = 0.50 }
local PAD = 0.05        -- fraction of the diamond kept clear around the stars
local ROUND = 0.05      -- tip rounding, as a fraction of the capsule thickness

-- Unit vertices of each star (inner points already scaled by their ratio), first outer point straight up.
local VERTS = {}
for _, n in ipairs(M.POINTS) do
  local v = {}
  for i = 0, 2 * n - 1 do
    local r = (i % 2 == 0) and 1 or RATIO[n]
    local a = -math.pi / 2 + i * math.pi / n
    v[#v + 1] = { r * math.cos(a), r * math.sin(a) }
  end
  VERTS[n] = v
end

local function fmt(x)
  local s = string.format("%.2f", x)
  s = string.gsub(s, "(%..-)0+$", "%1")
  s = string.gsub(s, "%.$", "")
  if s == "-0" then s = "0" end
  return s
end

-- Largest common star radius R for stars spaced `p` apart along the main axis so that every vertex stays
-- inside the (inset) diamond with PAD to spare and neighbouring stars never touch.
local function radiusFor(p, mainHalf, ax, by, thickness)
  local R = math.min(0.475 * p, 0.36 * thickness)
  for i = 1, M.COUNT do
    local base = math.abs(i - 3) * p / mainHalf
    for _, vert in ipairs(VERTS[M.POINTS[i]]) do
      local coef = math.abs(vert[1]) / ax + math.abs(vert[2]) / by
      local allowed = ((1 - PAD) - base) / coef
      if allowed < R then R = allowed end
    end
  end
  return R
end

-- length: size along the main axis (px), thickness: size across it (the bar thickness share), vertical: bool.
function M.layout(length, thickness, vertical)
  local W, H = length, thickness
  if vertical then W, H = thickness, length end
  local r = thickness * ROUND
  local ax, by = W / 2 - r, H / 2 - r
  local cx, cy = W / 2, H / 2
  local mainHalf = vertical and by or ax

  local bestR, bestP = 0, 0
  local pmax = mainHalf / 2
  for s = 1, 160 do
    local p = pmax * s / 160
    local R = radiusFor(p, mainHalf, ax, by, thickness)
    if R > bestR then bestR, bestP = R, p end
  end

  local centers = {}
  for i = 1, M.COUNT do
    local d = (i - 3) * bestP
    centers[i] = vertical and { cx, cy + d } or { cx + d, cy }
  end
  return {
    W = W, H = H, vertical = vertical and true or false, round = r,
    R = bestR, pitch = bestP, centers = centers, cx = cx, cy = cy, ax = ax, by = by,
  }
end

function M.starPoints(lay, i)
  local n = M.POINTS[i]
  local c = lay.centers[i]
  local pts = {}
  for _, vert in ipairs(VERTS[n]) do
    pts[#pts + 1] = fmt(c[1] + lay.R * vert[1]) .. "," .. fmt(c[2] + lay.R * vert[2])
  end
  return table.concat(pts, " ")
end

function M.diamondPoints(lay)
  local r = lay.round
  return table.concat({
    fmt(r) .. "," .. fmt(lay.cy),
    fmt(lay.cx) .. "," .. fmt(r),
    fmt(lay.W - r) .. "," .. fmt(lay.cy),
    fmt(lay.cx) .. "," .. fmt(lay.H - r),
  }, " ")
end

-- colors = { capsule, active, inactive } as "#rrggbb"
-- state  = { pos = active position or nil, occupied = { [i] = bool } or nil,
--            inactiveOpacity, occupiedOpacity }
function M.svg(lay, colors, state)
  local out = {}
  out[#out + 1] = string.format(
    '<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s">',
    fmt(lay.W), fmt(lay.H), fmt(lay.W), fmt(lay.H))
  -- the capsule: an inset diamond whose outline is stroked with round joins, which rounds the four tips
  out[#out + 1] = string.format(
    '<polygon points="%s" fill="%s" stroke="%s" stroke-width="%s" stroke-linejoin="round"/>',
    M.diamondPoints(lay), colors.capsule, colors.capsule, fmt(lay.round * 2))
  for i = 1, M.COUNT do
    if i ~= state.pos then
      local opacity = state.inactiveOpacity
      if state.occupied and state.occupied[i] then opacity = state.occupiedOpacity or opacity end
      local attr = ""
      if opacity < 0.995 then attr = string.format(' fill-opacity="%s"', fmt(opacity)) end
      out[#out + 1] = string.format('<polygon points="%s" fill="%s"%s/>', M.starPoints(lay, i), colors.inactive, attr)
    end
  end
  if state.pos and state.pos >= 1 and state.pos <= M.COUNT then
    out[#out + 1] = string.format('<polygon points="%s" fill="%s"/>', M.starPoints(lay, state.pos), colors.active)
  end
  out[#out + 1] = "</svg>"
  return table.concat(out, "")
end

-- Small stable hash for file names.
function M.hash(s)
  local h = 5381
  for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 4294967296 end
  return string.format("%08x", h)
end

return M
