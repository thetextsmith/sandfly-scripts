-- GoneMAD List Actions, for SandFly (script API v6+).
--
-- Collapses each list row's trailing "Menu" button into native SandFly
-- item actions (swipe up/down on the Actions reading control) and merges
-- the row into a single focus stop so swiping left/right moves cleanly
-- from artist to artist (e.g., System Tazvida -> Simon Chimbetu ->
-- Patrick Mukwamba) without ever landing on "Menu button".
--
-- HOW IT WORKS:
-- Uses SandFly Script API v6 declarative rules:
-- - `singleItem = true` merges the artist/track title and its trailing
--   "Menu" button into one unified row container.
-- - `buttonActions = true` automatically extracts every button inside
--   the row (including the "Menu" button) and exposes it in SandFly's
--   native Actions reading control (swipe down/up + double-tap) without
--   hijacking global swipeRight/swipeLeft gestures.

local manifest = {
  id = 'com.thetextsmith.gonemad-list-actions',
  name = 'GoneMAD List Actions',
  version = '1.2',
  author = 'Ishe Chinyoka, The Textsmith',
  description = 'Merges each GoneMAD library row into a single swipe stop and moves the trailing Menu button into the native Actions reading control.',
  minApiVersion = 6,
  testedApiVersion = 6,
  apps = { 'gonemad.gmmp' },
  permissions = { 'screen', 'actions', 'speech' },
  rules = {
    {
      -- Match any row inside GoneMAD's main RecyclerView / ListView that
      -- contains a trailing Menu / More options button
      parent = { className = 'RecyclerView' },
      hasChild = { contentDescription = 'Menu', clickable = true },
      singleItem = true,
      buttonActions = true,
    },
    {
      -- Fallback for rows where the button uses "More options" or sits inside a ListView
      parent = { className = 'RecyclerView' },
      hasChild = { contentDescription = 'More options', clickable = true },
      singleItem = true,
      buttonActions = true,
    },
    {
      parent = { className = 'ListView' },
      hasChild = { contentDescription = 'Menu', clickable = true },
      singleItem = true,
      buttonActions = true,
    },
  },
}

return manifest
