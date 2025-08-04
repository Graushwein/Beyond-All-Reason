if not RmlUi then
	return false
end
-- https://github.com/ChrisFloofyKitsune/Beyond-All-Reason/blob/c85a4e2574c4a7dcec8564b9838a81d3c8c1f3f0/luaui/Widgets/rml_gui_examples.lua
function widget:GetInfo()
	return {
		name = "RML Examples2",
		desc = "Test Cases / Examples for RmlUi",
		author = "ChrisFloofyKitsune",
		date = "2024",
		license = "https://unlicense.org/",
		layer = -100000,
		handler = true,
		enabled = false
	}
end

function TableToString(tbl, indent)
  if (type(tbl) == "table" and tbl.isPrototype) or (type(indent) == "table" and indent.isPrototype) then
    return "DON'T SEND PROTOs TO TableToString FUNCTION. IT WILL CRASH THE GAME!"
  end
  indent = indent or 4
  local str = ""
  str = str .. string.rep(".", indent) .. "{\n" -- Add indentation for nested tables
  if type(tbl) ~= "table" then -- Iterate through table elements
    str = str .. type(tbl) .. "=" .. tostring(tbl) -- If not a table, return its string representation
  else
    for k, v in pairs(tbl) do
      if (type(k) == "table" and k.isPrototype) or (type(v) == "table" and v.isPrototype) then
        return "DON'T SEND PROTOs TO TableToString FUNCTION. IT WILL CRASH!"
      end
      str = str .. string.rep(".", indent + 1)
      if type(k) == "string" then -- Format key
        str = str .. k .. " = "
      else
        str = str .. "[" .. tostring(k) .. "] = "
      end
      if type(v) == "table" then -- Handle different value types
        str = str .. TableToString(v, indent + 2) .. ",\n" -- Recursively call for nested tables
      elseif type(v) == "string"then
        str = str .. "\"" .. v .. "\",\n"
      else
        str = str .. tostring(v) .. ",\n"
      end
    end
  end
  str = str .. string.rep(".", indent) .. "}"
  return str
end

widget.rmlContext = nil
local document = nil
local data_handle = nil
local tabset = nil
local tab_index = 0

-- need to integrate so doesn't go over lobby
-- function widget:RecvLuaMsg(msg, playerID)
-- 	if msg:sub(1,18) == 'LobbyOverlayActive' then
-- 		chobbyInterface = (msg:sub(1,19) == 'LobbyOverlayActive1')
-- 	end
-- end

function widget:Initialize()
	widget.rmlContext = RmlUi.GetContext(widget.whInfo.name) -- was (widget.whInfo.name) or "shared"
	if not widget.rmlContext then
		widget.rmlContext = RmlUi.CreateContext(widget.whInfo.name)
	end

	data_handle = widget.rmlContext:OpenDataModel("data_model_test3", {
		tab_name2 = '',
	});

	document = widget.rmlContext:LoadDocument("luaui/RmlWidgets/rml_gui_examples2/rml_gui_examples2.rml", widget)
	document:ReloadStyleSheet()
	document:Show()

	tabset = document:QuerySelector('tabset')
	tabset = RmlUi.Element.As.ElementTabSet(tabset)
	tabset:AddEventListener('tabchange', function()
		local tab = document:QuerySelector('tab:selected')
		data_handle.tab_name2 = tab and tab.inner_rml or ""
	end)
	-- these elements are automatically created and must be interacted with programmatically
	tabset:QuerySelector('tabs'):SetClass('container', true)
	tabset:QuerySelector('panels'):SetClass('container', true)

	-- Refresh the active_tab to trigger the tabchange event
	tabset.active_tab = -1
	tabset.active_tab = 0
	RmlUi.SetDebugContext(widget.rmlContext)
end

function widget:Shutdown()
	RmlUi.SetDebugContext(nil)

	if document then
		document:Close()
	end

	if widget.rmlContext then
		widget.rmlContext:RemoveDataModel("data_model_test3")
		RmlUi.RemoveContext(widget.whInfo.name)
		widget.rmlContext = nil
	end
end

function widget:OnReloadClick()
	widgetHandler:DisableWidget(widget:GetInfo().name)
	widgetHandler:EnableWidget(widget:GetInfo().name)
end
