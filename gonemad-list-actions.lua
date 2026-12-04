-- GoneMAD List Actions, for SandFly (script API v2+).
--
-- Collapses each list row's trailing three-dot overflow/context menu
-- button into vertical swipe actions so horizontal swipes move cleanly
-- from Artist to Artist, Album to Album, Track to Track, or Folder to
-- Folder without stopping on the menu button after every single item.
--
-- TOUCH (inside any GoneMAD library/folder list):
-- - Swipe right / left : Moves directly to the next / previous row,
--                        skipping the trailing menu button and auto-scrolling
--                        at list edges.
-- - Swipe down / up    : Cycles the focused row's context menu actions
--                        (e.g., Play, Play Next, Enqueue, Add to Playlist,
--                        Details, Delete), speaking each action as you land.
-- - Double-tap         : Runs the selected action by opening the row's
--                        overflow menu and tapping that item. If no action
--                        was cycled, double-tap performs normal stock tap.
-- - Other screens      : Outside a list (such as the Now Playing screen or
--                        dialogs), returns false so stock gestures work normally.

local manifest = {
  id = 'com.thetextsmith.gonemad-list-actions',
  name = 'GoneMAD List Actions',
  version = '1.1',
  author = 'Ishe Chinyoka, The Textsmith',
  description = 'Skips the trailing context menu button when swiping left/right through GoneMAD lists (Artists, Albums, Songs, Folders) and exposes those menu items as swipe up/down actions activated with double-tap.',
  minApiVersion = 2,
  testedApiVersion = 6,
  apps = { 'gonemad.gmmp' },
  permissions = { 'screen', 'actions', 'input', 'speech' },
  commands = {
    { id = 'next_item', title = 'Next list item', gesture = 'swipeRight' },
    { id = 'prev_item', title = 'Previous list item', gesture = 'swipeLeft' },
    { id = 'next_action', title = 'Next row action', gesture = 'swipeDown' },
    { id = 'prev_action', title = 'Previous row action', gesture = 'swipeUp' },
    { id = 'run_action', title = 'Run selected row action', gesture = 'doubleTap' },
  },
}

-- ----------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------

local function textOf(item)
  if not item then return '' end
  local d = item.contentDescription
  if d and d ~= '' then return d end
  return item.text or ''
end

local function isInside(inner, outer)
  if not inner or not outer or not inner.bounds or not outer.bounds then
    return false
  end
  local cx = (inner.bounds.left + inner.bounds.right) / 2
  local cy = (inner.bounds.top + inner.bounds.bottom) / 2
  return cx >= outer.bounds.left and cx <= outer.bounds.right
     and cy >= outer.bounds.top and cy <= outer.bounds.bottom
end

-- ----------------------------------------------------------------
-- List & row detection
-- ----------------------------------------------------------------

local function findMainList()
  local lists = sf.screen.findAll({ className = 'RecyclerView' }, 10) or {}
  local best, bestArea = nil, -1
  for _, rv in ipairs(lists) do
    if rv.bounds then
      local w = rv.bounds.right - rv.bounds.left
      local h = rv.bounds.bottom - rv.bounds.top
      local area = w * h
      if w > 200 and h > 200 and area > bestArea then
        best, bestArea = rv, area
      end
    end
  end
  if best then return best end
  return sf.screen.find({ className = 'ListView' })
end

-- Identify the trailing overflow / context menu button inside a list row.
-- Matches explicit "More options" / "Menu" descriptions or a rightmost
-- clickable button inside the row container.
local function overflowButton(row)
  if not row or not row.bounds then return nil end
  local rowW = row.bounds.right - row.bounds.left
  if rowW <= 0 then return nil end

  local candidates = row:findAll({ clickable = true }, 15) or {}
  local rightmostBtn, maxLeft = nil, -1

  for _, btn in ipairs(candidates) do
    if btn ~= row and btn.bounds then
      local desc = textOf(btn):lower()
      if desc:find('more options', 1, true)
          or desc:find('menu', 1, true)
          or desc:find('context', 1, true)
          or desc:find('actions', 1, true) then
        return btn
      end

      -- Fallback: a compact clickable control anchored on the right edge
      local btnW = btn.bounds.right - btn.bounds.left
      if btnW > 0 and btnW < (rowW * 0.35) and btn.bounds.left > (row.bounds.left + rowW * 0.65) then
        if btn.bounds.left > maxLeft then
          rightmostBtn = btn
          maxLeft = btn.bounds.left
        end
      end
    end
  end

  return rightmostBtn
end

-- Collect all visible library rows (rows that have readable text and a menu button,
-- or standard clickable rows inside the main list).
local function listRows()
  local list = findMainList()
  if not list then return nil, nil end
  local kids = list:children() or {}
  local rows = {}
  for _, k in ipairs(kids) do
    if k.bounds and (k.bounds.bottom - k.bounds.top) > 20 then
      local label = textOf(k)
      local hasSubText = false
      if label == '' then
        local texts = k:findAll({}, 15) or {}
        for _, t in ipairs(texts) do
          if textOf(t) ~= '' then
            hasSubText = true
            break
          end
        end
      end
      if label ~= '' or hasSubText then
        rows[#rows + 1] = k
      end
    end
  end
  return rows, list
end

-- Build a stable identity string for a row from its text children
-- (excluding the overflow button's own label).
local function rowKey(row)
  if not row then return '' end
  local menuBtn = overflowButton(row)
  local parts = {}
  local nodes = row:findAll({}, 20) or {}
  for _, n in ipairs(nodes) do
    if n ~= menuBtn and not (menuBtn and isInside(n, menuBtn)) then
      local t = textOf(n)
      if t ~= '' then
        parts[#parts + 1] = t
      end
    end
  end
  if #parts == 0 then
    parts[1] = textOf(row)
  end
  return table.concat(parts, '|')
end

local function focusedRow()
  local f = sf.screen.focused()
  if not f then return nil end
  local rows = listRows()
  if not rows then return nil end
  for _, r in ipairs(rows) do
    if f == r or isInside(f, r) then
      return r
    end
  end
  return nil
end

-- ----------------------------------------------------------------
-- Traversal: swipe right / left, artist to artist / track to track
-- ----------------------------------------------------------------

local function rowKeys(rows)
  local s = {}
  for _, r in ipairs(rows) do
    s[rowKey(r)] = true
  end
  return s
end

local function scrollForMore(list, rows, forward)
  local before = rowKeys(rows)
  for _ = 1, 3 do
    if forward then list:scrollForward() else list:scrollBackward() end
    sf.sleep(350)
    local now = listRows()
    if not now then return nil end
    for _, r in ipairs(now) do
      if not before[rowKey(r)] then
        return now
      end
    end
  end
  return nil
end

local function moveItem(dir)
  local rows, list = listRows()
  if not rows or #rows == 0 then
    return false -- Not in a list (e.g. Now Playing): let stock swipe run
  end

  local cur = focusedRow()
  if not cur then
    -- Focus is outside the list (e.g. tabs/toolbar): let stock navigation work
    return false
  end

  local idx = nil
  for i, r in ipairs(rows) do
    if r == cur then idx = i break end
  end
  if not idx then
    for i, r in ipairs(rows) do
      if rowKey(r) == rowKey(cur) then idx = i break end
    end
  end
  if not idx then return false end

  local target = rows[idx + dir]
  if target then
    target:focus()
    return true
  end

  local grown = scrollForMore(list, rows, dir > 0)
  if grown then
    local before = rowKeys(rows)
    local edge = dir > 0 and grown[#grown] or grown[1]
    if dir > 0 then
      for _, r in ipairs(grown) do
        if not before[rowKey(r)] then edge = r break end
      end
    else
      for i = #grown, 1, -1 do
        if not before[rowKey(grown[i])] then edge = grown[i] break end
      end
    end
    if edge then
      edge:focus()
      return true
    end
  end

  sf.speak(dir > 0 and 'End of list' or 'Start of list')
  return true
end

-- ----------------------------------------------------------------
-- Row context menu actions: dynamic discovery, cycle, and run
-- ----------------------------------------------------------------

-- Cache discovered menu labels per screen/view so we only probe once
local cachedMenuLabels = nil
local pending = nil -- { key = ..., idx = ..., labels = ... }

local FALLBACK_ACTIONS = {
  'Play',
  'Play Next',
  'Enqueue',
  'Add to Playlist',
  'Details',
  'Delete',
}

sf.onFocus(function(item)
  if pending and item then
    local r = focusedRow()
    if not r or rowKey(r) ~= pending.key then
      pending = nil
    end
  end
end)

-- Opens the row's overflow button once to read the live popup menu items,
-- caches them for the session, and closes the popup cleanly.
local function discoverActions(row)
  if cachedMenuLabels and #cachedMenuLabels > 0 then
    return cachedMenuLabels
  end

  local btn = overflowButton(row)
  if not btn then
    return FALLBACK_ACTIONS
  end

  btn:click()
  sf.sleep(300)

  local discovered = {}
  local seen = {}
  local popups = sf.screen.findAll({ className = 'ListView' }, 5) or {}
  local container = popups[#popups]

  if container then
    local items = container:findAll({}, 30) or {}
    for _, it in ipairs(items) do
      local t = textOf(it):match('^%s*(.-)%s*$')
      if t ~= '' and not seen[t] then
        seen[t] = true
        discovered[#discovered + 1] = t
      end
    end
  end

  -- Dismiss the probe popup by pressing Back
  if sf.actions and sf.actions.back then
    sf.actions.back()
  elseif sf.back then
    sf.back()
  end
  sf.sleep(200)
  row:focus()

  if #discovered > 0 then
    cachedMenuLabels = discovered
    return discovered
  end

  return FALLBACK_ACTIONS
end

local function cycleAction(dir)
  local row = focusedRow()
  if not row then
    return false -- Outside list: preserve stock swipeUp/swipeDown
  end

  local btn = overflowButton(row)
  if not btn then
    return false
  end

  local key = rowKey(row)
  local labels = discoverActions(row)

  if not pending or pending.key ~= key then
    pending = {
      key = key,
      idx = dir > 0 and 1 or #labels,
      labels = labels,
    }
  else
    pending.labels = labels
    pending.idx = pending.idx + dir
    if pending.idx > #labels then pending.idx = 1 end
    if pending.idx < 1 then pending.idx = #labels end
  end

  sf.speak(labels[pending.idx])
  return true
end

local function runAction()
  local row = focusedRow()
  if not row then
    return false
  end

  -- If the user hasn't cycled an action on this row, return false so
  -- stock double-tap opens/plays the Artist, Album, Track, or Folder.
  if not pending or pending.key ~= rowKey(row) then
    return false
  end

  local chosen = pending.labels[pending.idx]
  pending = nil

  local btn = overflowButton(row)
  if not btn then
    sf.speak('Menu unavailable')
    return true
  end

  btn:click()
  local target = sf.screen.waitFor({ text = chosen }, 2000, 100)
  if not target then
    sf.speak(chosen .. ' not available')
    return true
  end

  local parent = target:parent()
  if parent and parent.clickable then
    parent:click()
  else
    target:click()
  end
  return true
end

-- ----------------------------------------------------------------
-- Command wiring
-- ----------------------------------------------------------------

sf.onCommand('next_item', function(event) return moveItem(1) end)
sf.onCommand('prev_item', function(event) return moveItem(-1) end)
sf.onCommand('next_action', function(event) return cycleAction(1) end)
sf.onCommand('prev_action', function(event) return cycleAction(-1) end)
sf.onCommand('run_action', function(event) return runAction() end)

return manifest
