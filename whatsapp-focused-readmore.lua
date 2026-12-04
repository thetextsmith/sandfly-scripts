local manifest = {
  id = "com.thetextsmith.whatsapp_focused_read_more",
  name = "WhatsApp Focused Read More Expander",
  homepage = "https://github.com/thetextsmith/sandfly-scripts/tree/main/whatsapp-focused-readmore",
  author = "Ishe Chinyoka, the Textsmith",
  minApiVersion = 6,
  testedApiVersion = 6,
  apps = {
    "com.whatsapp"
  },
  permissions = {
    "screen",
    "speech"
  },
  description = "Expands 'Read more' links inside the currently focused WhatsApp message only.",
  version = "0.4.0"
}

-- Helper: Resolve the Enclosing WhatsApp Message Container
-- Walks upward from the focused node until it reaches the chat bubble / list row
-- right below the RecyclerView/ListView so sibling messages are never touched.
local function getFocusedMessageContainer(focusedNode)
    local current = focusedNode
    local candidate = focusedNode

    while current ~= nil do
        local parent = current.parent
        if parent == nil then
            break
        end

        local cls = parent.className or ""
        if cls:find("RecyclerView") or cls:find("ListView") then
            return current
        end

        candidate = current
        current = parent
    end

    return candidate
end

-- Helper: Find All 'Read more' Nodes Inside the Focused Bubble Only
local function findReadMoreInSubtree(node, matches)
    if node == nil then
        return
    end

    local text = node.text or node.contentDescription
    if text ~= nil then
        local cleaned = text:match("^%s*(.-)%s*$"):lower()
        if cleaned == "read more"
            or cleaned == "...read more"
            or cleaned == "…read more"
            or cleaned:sub(-9) == "read more" then
            table.insert(matches, node)
        end
    end

    if node.children ~= nil then
        for i = 1, #node.children do
            findReadMoreInSubtree(node.children[i], matches)
        end
    end
end

-- Helper: Trigger Click on the 'Read more' Node (or its Clickable Wrapper)
local function triggerExpand(node, boundaryNode)
    if node:click() then
        return true
    end

    local current = node.parent
    while current ~= nil do
        if current.clickable and current:click() then
            return true
        end
        if current == boundaryNode then
            break
        end
        current = current.parent
    end

    return false
end

-- Public Command: Expand 'Read more' in the Currently Focused Message Only
function expandFocusedReadMore()
    local root = sf.screen.getRootNode()
    if root == nil then
        sf.speak("Screen unavailable.")
        return
    end

    if root.packageName ~= nil and root.packageName ~= "com.whatsapp" then
        sf.speak("Not in WhatsApp.")
        return
    end

    local focused = nil
    if sf.screen.getFocusedNode ~= nil then
        focused = sf.screen.getFocusedNode()
    elseif root.findFocus ~= nil then
        focused = root:findFocus()
    end

    if focused == nil then
        sf.speak("No message focused.")
        return
    end

    local messageBubble = getFocusedMessageContainer(focused)
    local targets = {}
    findReadMoreInSubtree(messageBubble, targets)

    if #targets == 0 then
        sf.speak("No Read more in this message.")
        return
    end

    local totalExpanded = 0
    local maxPasses = 20

    for pass = 1, maxPasses do
        local currentTargets = {}
        findReadMoreInSubtree(messageBubble, currentTargets)
        if #currentTargets == 0 then
            break
        end

        local clickedThisPass = false
        for i = 1, #currentTargets do
            if triggerExpand(currentTargets[i], messageBubble) then
                totalExpanded = totalExpanded + 1
                clickedThisPass = true
            end
        end

        if not clickedThisPass then
            break
        end
    end

    if totalExpanded > 0 then
        sf.speak("Expanded " .. totalExpanded .. " Read more items.")
    else
        sf.speak("Could not expand Read more.")
    end
end

return manifest
