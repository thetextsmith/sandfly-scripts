-- Continuous Screen-Off Reader, for SandFly (script API v2+).
--
-- Automatically detects when accessibility focus lands on a long article
-- or message (280+ characters), splits it into paragraphs in RAM, and
-- reads sequentially so playback survives the 30-second screen timeout
-- and continues through device lock.
--
-- Also registers optional commands in SandFly Settings (unbound by default,
-- or bindable to gestures/keys if desired) to pause/resume or stop early.

local manifest = {
  id = 'com.thetextsmith.continuous_screen_reader',
  name = 'Continuous Screen-Off Reader',
  version = '1.0',
  author = 'Ishe Chinyoka, The Textsmith',
  description = 'Automatically buffers long focused text (280+ chars) into sequential paragraphs and continues reading uninterrupted even after the screen locks.',
  minApiVersion = 2,
  testedApiVersion = 6,
  permissions = { 'screen', 'speech' },
  commands = {
    { id = 'toggle_pause', title = 'Pause or resume continuous reader' },
    { id = 'stop_reader', title = 'Stop continuous reader' },
  },
}

-- ----------------------------------------------------------------
-- Configuration & State
-- ----------------------------------------------------------------

local MIN_ARTICLE_LENGTH = 280
local speechQueue = {}
local currentIndex = 0
local isPlaying = false
local isPaused = false
local playbackId = 0
local lastSignature = ''

-- ----------------------------------------------------------------
-- Helpers
-- ----------------------------------------------------------------

local function extractText(item)
  if not item then return '' end
  local t = item.text
  if t and t ~= '' then return t end
  local d = item.contentDescription
  if d and d ~= '' then return d end
  return ''
end

local function currentPackage()
  local ok, app = pcall(sf.app)
  if ok and app and app.packageName then
    return app.packageName
  end
  return ''
end

local function splitIntoParagraphs(rawText, buffer)
  local normalized = rawText:gsub('\r\n', '\n'):gsub('\r', '\n')
  for line in normalized:gmatch('([^\n]+)') do
    local trimmed = line:match('^%s*(.-)%s*$')
    if #trimmed > 1 then
      buffer[#buffer + 1] = trimmed
    end
  end
end

local function stopPlayback(announce)
  playbackId = playbackId + 1
  isPlaying = false
  isPaused = false
  speechQueue = {}
  currentIndex = 0
  lastSignature = ''
  if sf.speech and sf.speech.stop then
    sf.speech.stop()
  end
  if announce then
    sf.speak('Stopped')
  end
end

local function speakNext()
  if not isPlaying or isPaused then
    return
  end

  currentIndex = currentIndex + 1

  if currentIndex <= #speechQueue then
    local activeId = playbackId
    sf.speak(speechQueue[currentIndex], {
      queue = true,
      onDone = function()
        if activeId ~= playbackId or not isPlaying or isPaused then
          return
        end
        speakNext()
      end
    })
  else
    isPlaying = false
    isPaused = false
    lastSignature = ''
  end
end

local function startReading(rawText)
  local trimmed = rawText:match('^%s*(.-)%s*$')
  if #trimmed < MIN_ARTICLE_LENGTH then
    return
  end

  local sig = tostring(#trimmed) .. ':' .. trimmed:sub(1, 60)
  if isPlaying and sig == lastSignature then
    return
  end

  playbackId = playbackId + 1
  lastSignature = sig
  speechQueue = {}
  currentIndex = 0
  isPaused = false

  splitIntoParagraphs(trimmed, speechQueue)
  if #speechQueue == 0 then
    return
  end

  isPlaying = true
  if sf.speech and sf.speech.stop then
    sf.speech.stop()
  end
  speakNext()
end

-- ----------------------------------------------------------------
-- Automatic Focus Watcher (genuine SandFly sf.onFocus hook)
-- ----------------------------------------------------------------

sf.onFocus(function(item)
  if not item then
    return
  end

  local pkg = currentPackage()

  -- Ignore Keyguard / lock-screen focus shifts when the 30s timeout fires
  if pkg == 'com.android.systemui' then
    return
  end

  local text = extractText(item)
  if #text >= MIN_ARTICLE_LENGTH then
    startReading(text)
  elseif isPlaying then
    -- User intentionally moved focus to a shorter UI item while unlocked
    stopPlayback(false)
  end
end)

-- ----------------------------------------------------------------
-- Optional Commands (listed in SandFly script settings)
-- ----------------------------------------------------------------

sf.onCommand('toggle_pause', function(event)
  if #speechQueue == 0 then
    return false
  end

  if isPlaying and not isPaused then
    playbackId = playbackId + 1
    isPaused = true
    if sf.speech and sf.speech.stop then
      sf.speech.stop()
    end
    sf.speak('Paused at ' .. currentIndex .. ' of ' .. #speechQueue)
    return true
  elseif isPaused then
    playbackId = playbackId + 1
    isPaused = false
    isPlaying = true
    currentIndex = currentIndex - 1
    speakNext()
    return true
  end

  return false
end)

sf.onCommand('stop_reader', function(event)
  if not isPlaying and not isPaused then
    return false
  end
  stopPlayback(true)
  return true
end)

return manifest
