--!nonstrict
-- Star workspace indicator for the Umbriel compositor.
--
-- Umbriel streams a full snapshot of its workspaces on every change. This widget keeps the list for the
-- output the bar is on, works out which workspace is active, and draws one image: a diamond capsule with
-- five stars (3, 4, 5, 6 and 7 points) for workspaces 1 to 5. The active star gets the "active" colour.

local S = require("./lib/stars.luau")

-- ── settings ───────────────────────────────────────────────────────────

local function num(key, fallback, lo, hi)
  local v = noctalia.getConfig(key)
  if type(v) ~= "number" then v = fallback end
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

local HEIGHT = math.floor(num("height", 26, 12, 48) + 0.5)
local LENGTH = math.floor(num("length", 0, 0, 400) + 0.5)
if LENGTH <= 0 then LENGTH = math.floor(HEIGHT * S.DEFAULT_RATIO + 0.5) end
if LENGTH < HEIGHT * 2 then LENGTH = HEIGHT * 2 end
local INACTIVE_OPACITY = num("inactive_opacity", 0.6, 0.15, 1)
local OCCUPIED_OPACITY = math.min(1, INACTIVE_OPACITY + 0.3)
local SHOW_OCCUPIED = noctalia.getConfig("show_occupied") == true
local SCROLL = noctalia.getConfig("scroll_switch") ~= false
local SCROLL_REVERSE = noctalia.getConfig("scroll_reverse") == true
local CLICK = noctalia.getConfig("click_action") or "none"

local VERTICAL = barWidget.isVertical() and true or false
local OUTPUT = barWidget.outputName()
local LAYOUT = S.layout(LENGTH, HEIGHT, VERTICAL)

-- ── colours ────────────────────────────────────────────────────────────
-- A setting is a palette role ("secondary", "on_secondary", ...) or a #rrggbb value. An unknown role falls
-- back to the default, and failing that to a fixed colour, so a typo never leaves the widget blank.

local LAST_RESORT = { capsule = "#a78bfa", active = "#1c1b22", inactive = "#2a2540" }

local function colorOf(name)
  if type(name) ~= "string" then return nil end
  name = string.match(name, "^%s*(.-)%s*$")
  if name == "" then return nil end
  if string.match(name, "^#%x%x%x%x%x%x") then return string.lower(string.sub(name, 1, 7)) end
  local c = noctalia.getColor(name)
  if type(c) == "string" and string.match(c, "^#%x%x%x%x%x%x") then return string.lower(string.sub(c, 1, 7)) end
  return nil
end

local function pick(setting, defaultRole, last)
  return colorOf(noctalia.getConfig(setting)) or colorOf(defaultRole) or last
end

local function currentColors()
  return {
    capsule = pick("capsule_color", "secondary", LAST_RESORT.capsule),
    active = pick("active_color", "surface", LAST_RESORT.active),
    inactive = pick("inactive_color", "on_secondary", LAST_RESORT.inactive),
  }
end

-- ── image files ────────────────────────────────────────────────────────
-- Colours and the active star are baked into an SVG, so every distinct look is its own file. A new file
-- name (never an overwrite) means the host cannot show a stale cached image. Files from a previous palette
-- are deleted whenever the palette or a size setting changes.

local DIR = noctalia.pluginDataDir()
local written = {}
local currentBase = nil
local lastSig = nil
local lastView = nil

local function ensure(base, key, svg)
  local path = DIR .. "/stars-" .. base .. "-" .. key .. ".svg"
  if written[path] then return path end
  if not noctalia.fileExists(path) then
    if not noctalia.writeFile(path, svg) then return nil end
  end
  written[path] = true
  return path
end

local function prune(base)
  if not noctalia.removeFile then return end
  local names = noctalia.listDir(DIR)
  if not names then return end
  for _, name in ipairs(names) do
    local b = string.match(name, "^stars%-(%x+)%-")
    if b and b ~= base then noctalia.removeFile(DIR .. "/" .. name) end
  end
end

local function baseKey(colors)
  return S.hash(table.concat({
    VERTICAL and "v" or "h", LENGTH, HEIGHT, colors.capsule, colors.active, colors.inactive,
    string.format("%.2f/%.2f", INACTIVE_OPACITY, OCCUPIED_OPACITY),
  }, "|"))
end

local function show(view, tip)
  local colors = currentColors()
  local base = baseKey(colors)
  local occupied, key = nil, tostring(view and view.pos or 0)
  if SHOW_OCCUPIED and view then
    occupied = view.occupied
    local bits = {}
    for i = 1, S.COUNT do bits[i] = occupied[i] and "1" or "0" end
    key = key .. "-" .. table.concat(bits)
  end
  local sig = base .. "|" .. key .. "|" .. tip
  if sig == lastSig then return end
  lastSig = sig

  if base ~= currentBase then
    prune(base)
    currentBase = base
    written = {}
  end
  local svg = S.svg(LAYOUT, colors, {
    pos = view and view.pos or nil, occupied = occupied,
    inactiveOpacity = INACTIVE_OPACITY, occupiedOpacity = OCCUPIED_OPACITY,
  })
  local path = ensure(base, key, svg)
  if not path then
    noctalia.log("star-workspaces: could not write " .. DIR)
    return
  end
  barWidget.render(ui.image({ path = path, width = LAYOUT.W, height = LAYOUT.H, fit = "stretch", tooltip = tip }))
end

-- ── workspaces ─────────────────────────────────────────────────────────

local workspaces = nil     -- latest snapshot from Umbriel, nil until the first one

local function focusedOutput(all)
  for _, ws in ipairs(all) do
    if type(ws) == "table" and ws.focused == true then return ws.output end
  end
  return nil
end

-- The workspaces of this bar's monitor in position order, and which of them is active.
local function viewOf()
  local all = type(workspaces) == "table" and workspaces or {}
  local want = (OUTPUT ~= nil and OUTPUT ~= "") and OUTPUT or focusedOutput(all)

  local function collect(output)
    local list = {}
    for i, ws in ipairs(all) do
      if type(ws) == "table" and (output == nil or ws.output == output) then
        list[#list + 1] = { ws = ws, order = i }
      end
    end
    return list
  end

  local list = collect(want)
  if #list == 0 and #all > 0 then list = collect(focusedOutput(all)) end   -- connector name did not match

  -- Position order comes from `index`; sorting (instead of trusting it as 1-based) works whether Umbriel
  -- numbers from 0 or 1, and keeps the original order for ties.
  table.sort(list, function(a, b)
    local ia, ib = tonumber(a.ws.index) or math.huge, tonumber(b.ws.index) or math.huge
    if ia ~= ib then return ia < ib end
    return a.order < b.order
  end)

  local pos = nil
  for i, e in ipairs(list) do
    if e.ws.active == true then pos = i break end
  end
  if not pos then
    for i, e in ipairs(list) do
      if e.ws.focused == true then pos = i break end
    end
  end

  local occupied = {}
  for i = 1, math.min(#list, S.COUNT) do
    local ws = list[i].ws
    occupied[i] = ws.occupied == true or (tonumber(ws.window_count) or 0) > 0
  end
  local name = pos and list[pos].ws.name or nil
  return { pos = pos, count = #list, occupied = occupied, name = name, output = want }
end

local function tooltipFor(view)
  if not view.pos then return noctalia.tr("tooltip.none") end
  local name = view.name
  if name ~= nil and tostring(name) ~= "" and tostring(name) ~= tostring(view.pos) then
    return noctalia.tr("tooltip.named", { n = view.pos, name = tostring(name) })
  end
  return noctalia.tr("tooltip.workspace", { n = view.pos, count = view.count })
end

local function refresh()
  if workspaces == nil then
    lastView = nil
    show(nil, noctalia.tr("tooltip.waiting"))
    return
  end
  local view = viewOf()
  lastView = view
  show(view, tooltipFor(view))
end

local function safely(label, fn, ...)
  local ok, err = pcall(fn, ...)
  if not ok then noctalia.log("star-workspaces: " .. label .. " failed: " .. tostring(err)) end
end

local function onEvent(event, data)
  safely("event", function()
    if event == "workspaces" then
      workspaces = type(data) == "table" and data or {}
      refresh()
    elseif event == "reset" then
      workspaces = nil
      refresh()
    elseif event == "error" then
      noctalia.log("star-workspaces: Umbriel refused the subscription: " .. tostring(data))
    end
  end)
end

-- ── actions ────────────────────────────────────────────────────────────

local function umbrielAction(action)
  if noctalia.umbriel and noctalia.umbriel.action then
    noctalia.umbriel.action(action)
  end
end

function onScroll(axis, steps, startsGesture)
  if not SCROLL or not startsGesture or lastView == nil or lastView.count < 1 then return end
  local dir = (steps or 0) > 0 and 1 or -1
  if SCROLL_REVERSE then dir = -dir end
  local current = lastView.pos
  local target = current and (current + dir) or 1
  if target < 1 then target = 1 end
  if target > lastView.count then target = lastView.count end
  if target == current then return end
  local action = { action = "workspace-switch", workspace = target }
  if lastView.output ~= nil and lastView.output ~= "" then action.output = lastView.output end
  umbrielAction(action)
end

function onClick()
  if CLICK == "overview" then umbrielAction({ action = "overview-toggle" }) end
end

-- ── lifecycle ──────────────────────────────────────────────────────────

if not DIR then
  noctalia.log("star-workspaces: no plugin data directory; cannot draw")
  barWidget.setGlyph("stars")
  barWidget.setTooltip(noctalia.tr("tooltip.unsupported"))
else
  noctalia.mkdirAll(DIR)

  local compositor = noctalia.compositor
  local name = compositor and compositor.name and compositor.name() or nil
  local handle = nil
  if compositor and compositor.subscribe and (name == nil or name == "umbriel") then
    handle = compositor.subscribe({ events = { "workspaces" } }, onEvent)
  end

  if handle == nil then
    noctalia.log("star-workspaces: the Umbriel compositor was not detected (compositor: " .. tostring(name) .. ")")
    show(nil, noctalia.tr("tooltip.unsupported"))
  else
    refresh()   -- the capsule with no active star until Umbriel sends its first snapshot
  end

  -- Palette changes arrive as no event, so look for them once a second. An unchanged palette costs three
  -- colour lookups and a string compare; nothing is written or redrawn.
  noctalia.setUpdateInterval(1000)
  function update()
    safely("palette check", refresh)
  end
end
