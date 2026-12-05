local manifest = {
  id = "com.thetextsmith.scripts.sf.whatsapp_clean_messages",
  name = "WhatsApp clean messages",
  author = "Ishe Chinyoka, the Textsmith",
  minApiVersion = 6,
  testedApiVersion = 6,
  apps = {
    "com.whatsapp"
  },
  permissions = {
    "speech",
    "screen"
  },
  description = "Removes the Read more links from WhatsApp messages.",
  version = "1.0",
  rules = {
    {
      match = {
        className = "View",
        clickable = true,
        matches = "^read more$",
        field = "contentDescription"
      },
      hide = "all"
    },
    {
      match = {
        className = "View",
        clickable = true,
        matches = "^read more$",
        field = "text"
      },
      hide = "all"
    }
  }
}

sf.onFocus(function(item, text)
  if text and text:lower():find('read more', 1, true) then
    local t = text:gsub('[%.…]*%s*[Rr]ead [Mm]ore', '')
    return t
  end
end)
