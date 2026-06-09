local function is_breakable_path(text)
  if text:find("\n", 1, true) or text:find(" -> ", 1, true) then
    return false
  end

  if text:match("^https?://") or text:match("^git@") then
    return true
  end

  if text:match("^%.?%.?[/\\]") or text:match("^[A-Za-z]:[/\\]") then
    return true
  end

  return text:find("/", 1, true) ~= nil
      or text:find("\\", 1, true) ~= nil
end

function Code(element)
  if FORMAT:match("latex") and is_breakable_path(element.text) then
    return pandoc.RawInline(
      "latex",
      "{\\urlstyle{tt}\\path{" .. element.text .. "}}"
    )
  end
end