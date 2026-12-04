-- WhatsApp Focused Read More Expander, for SandFly (script API v2+).
--
-- Expands all "Read more" links inside the currently focused WhatsApp
-- message on demand via an assignable SandFly command (no default gesture
-- claimed, so users bind whatever gesture or key they prefer in Settings).
--
-- WHY ON-DEMAND INSTEAD OF AUTOMATIC:
-- In busy channels (like Ignite Zimbabwe) with many massive copy-pasted
-- articles, running automatically on every swipe slows down navigation
-- as you pass by messages. Running via a bound command lets you scroll
-- past articles quickly and trigger expansion only on the exact message
-- you want to read—looping up to 100 passes with brief layout pauses so
-- even 30+ cascading "Read more" spans unravel completely.

local manifest = {
  id = 'com.thetextsmith.whatsapp_focused_read_more',
  name = 'WhatsApp Focused Read More Expander',
  version = '1.0',
  author = 'Ishe Chinyoka, The Textsmith',
  description = 'Expands all "Read more" spans inside the currently focused WhatsApp message when triggered by your assigned gesture or shortcut.',
  minApiVersion = 2,
  testedApiVersion = 6,
  apps = { 'com.whatsapp' },
  permissions = { 'screen', 'actions', 'input', 'speech' },
  commands = {
    { id = 'expand_read_more', title = 'Expand Read More in focused message' },
  },
}

-- ----------------------------------------------------------------
-- Small helpers
-- ----------------------------------------------------------------

local function textOf(item)
  if not item then return '' end
  local t = item.text
  if t and t ~= '' then return t end
  local d = item.contentDescription
  if d and d ~= '' then return d end
  return ''
end

local function isReadMoreLabel(raw)
  if not raw or raw == '' then return false end
  local cleaned = raw:match('^%s*(.-)%s*$'):lower()
  return cleaned == 'read more'
      or cleaned == '...read more'
      or cleaned == '…read more'
      or cleaned:sub(-9) == 'read more'
end

-- Walk upward from the focused node until we hit the direct row child
-- inside WhatsApp's RecyclerView / ListView so sibling messages are never touched.
local function getFocusedMessageBubble(focusedNode)
  local current = focusedNode
  local candidate = focusedNode

  while current ~= nil do
    local parent = current:parent()
    if parent == nil then
      break
    end

    local cls = parent.className or ''
    if cls:find('RecyclerView', 1, true) or cls:find('ListView', 1, true) then
      return current
    end

    candidate = current
    current = parent
  end

  return candidate
end

-- Find all "Read more" nodes strictly inside the focused message bubble
local function findReadMoreTargets(bubble)
  local matches = {}
  if not bubble then return matches end

  local nodes = bubble:findAll({}, 60) or {}
  for _, node in ipairs(nodes) do
    if isReadMoreLabel(textOf(node)) then
      matches[#matches + 1] = node
    end
  end

  -- Fallback if the bubble itself holds the label directly
  if #matches == 0 and isReadMoreLabel(textOf(bubble)) then
    matches[1] = bubble
  end

  return matches
end

-- Click the "Read more" span directly, or walk up to its clickable wrapper
-- without ever climbing above the message bubble boundary.
local function triggerExpand(node, boundaryNode)
  if node:click() then
    return true
  end

  local current = node:parent()
  while current ~= nil do
    if current.clickable and current:click() then
      return true
    end
    if current == boundaryNode then
      break
    end
    current = current:parent()
  end

  return false
end

-- ----------------------------------------------------------------
-- Command: Unravel all "Read more" items in the focused message
-- ----------------------------------------------------------------

local function expandFocusedMessage()
  local focused = sf.screen.focused()
  if not focused then
    sf.speak('No message focused')
    return true
  end

  local bubble = getFocusedMessageBubble(focused)
  local initialTargets = findReadMoreTargets(bubble)

  if #initialTargets == 0 then
    sf.speak('No Read more in this message')
    return true
  end

  local totalExpanded = 0
  local maxPasses = 100

  for _ = 1, maxPasses do
    -- Re-resolve the focused bubble each pass because WhatsApp's RecyclerView
    -- rebinds the view holder as the message grows taller
    local curFocus = sf.screen.focused() or focused
    local activeBubble = getFocusedMessageBubble(curFocus)
    local targets = findReadMoreTargets(activeBubble)

    if #targets == 0 then
      break
    end

    local clickedThisPass = false
    for _, target in ipairs(targets) do
      if triggerExpand(target, activeBubble) then
        totalExpanded = totalExpanded + 1
        clickedThisPass = true
        -- Brief pause so WhatsApp finishes unfolding the text and revealing
        -- the next nested "Read more" span before we re-scan
        sf.sleep(150)
        break
      end
    end

    if not clickedThisPass then
      break
    end
  end

  if totalExpanded > 0 then
    sf.speak('Expanded ' .. totalExpanded .. ' Read more items')
  else
    sf.speak('Could not expand Read more')
  end

  return true
end

sf.onCommand('expand_read_more', function(event)
  return expandFocusedMessage()
end)

return manifest
