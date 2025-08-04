if not RmlUi then
    return
end

local widget = widget ---@type Widget

function widget:GetInfo()
    return {
        name = "Easy Alerts GUI",
        desc = "Customize all your alerts!",
        author = "Graushwein",
        date = "2025",
        license = "GNU GPL, v2 or later",
        layer = -1000000,
        enabled = true, -- Set to true to enable the widget by default
    }
end

function TableToString(tbl, indent)
  if (type(tbl) == "table" and tbl.isPrototype) or (type(indent) == "table" and indent.isPrototype) then
    return "DON'T SEND PROTOs TO TableToString FUNCTION. IT WILL CRASH THE GAME!"
  end
  indent = indent or 4
  local str = ""
  str = str .. string.rep(".", indent) .. "{\n" -- Add indentation for nested tables
  if type(tbl) ~= "table" and type(tbl) ~= "userdata" then -- Iterate through table elements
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
      if type(v) == "table" or type(tbl) ~= "userdata" then -- Handle different value types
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


-- Constants
local WIDGET_NAME = "Easy Alerts GUI"
local MODEL_NAME = "easy_alerts_model"
local RML_PATH = "luaui/rmlwidgets/rml_easy_alerts/rml_easy_alerts.rml"

-- Widget state
local document
local dm_handle

-- Initial data model - Used only for setting the initial state of the model, not for updates, for this use the dm_handle.
local init_model = {
    -- String data with dynamic content
    message = "Hello! This text comes from the Lua data model and demonstrates variable binding.",
    
    -- Array of objects - demonstrates iteration
    testArray = {
        { name = "Configuration", value = 100 },
        { name = "Game State", value = 200 },
        { name = "UI Controls", value = 300 },
        { name = "User Preferences", value = 400 },
    },
    
    -- Tab system state (controlled by data binding)
    activeTab = "", -- Start empty for landing page.

    -- Current time for demonstrations
    currentTime = os.date("%H:%M:%S"),
    
    -- Debug mode toggle
    debugMode = false,
    
    unit = "TestUnit",

    options = {
        { value = "testA", text = "Test Option A" },
        { value = "testB", text = "Test Option B" },
        { value = "testC", text = "Test Option C" },
    },
}

-- Widget lifecycle functions
function widget:Initialize()

    -- Initialize the widget
    Spring.Echo(WIDGET_NAME .. ": Initializing widget...")
    
    -- Get the shared RML context
    widget.rmlContext = RmlUi.GetContext("shared")
    if not widget.rmlContext then
        Spring.Echo(WIDGET_NAME .. ": ERROR - Failed to get RML context")
        return false
    end

    -- Create and bind the data model
    dm_handle = widget.rmlContext:OpenDataModel(MODEL_NAME, init_model)
    if not dm_handle then
        Spring.Echo(WIDGET_NAME .. ": ERROR - Failed to create data model '" .. MODEL_NAME .. "'")
        return false
    end
    
    -- Set up data model change listeners
    
    Spring.Echo(WIDGET_NAME .. ": Data model created successfully")

    -- Load the RML document
    document = widget.rmlContext:LoadDocument(RML_PATH, widget)
    if not document then
        Spring.Echo(WIDGET_NAME .. ": ERROR - Failed to load document: " .. RML_PATH)
        widget:Shutdown()
        return false
    end

    -- Apply styles and show the document
    document:ReloadStyleSheet()
    document:Show()
    
    Spring.Echo(WIDGET_NAME .. ": Widget initialized successfully")
    
    return true
end

function widget:Shutdown()
    Spring.Echo(WIDGET_NAME .. ": Shutting down widget...")
    
    -- Clean up data model
    if widget.rmlContext and dm_handle then
        widget.rmlContext:RemoveDataModel(MODEL_NAME)
        dm_handle = nil
    end
    
    -- Close document
    if document then
        document:Close()
        document = nil
    end
    
    widget.rmlContext = nil
    Spring.Echo(WIDGET_NAME .. ": Shutdown complete")
end

-- Development helper function for hot reloading
function widget:Reload(event)
    Spring.Echo(WIDGET_NAME .. ": Reloading widget (event: " .. tostring(event) .. ")")
    widget:Shutdown()
    widget:Initialize()
end

-- Update current time (can be called periodically or in response to events)
function widget:UpdateCurrentTime()
    if dm_handle then
        dm_handle.currentTime = os.date("%H:%M:%S")
        Spring.Echo(WIDGET_NAME .. ": Updated current time to: " .. dm_handle.currentTime)
    end
end

-- Example of how to update the data model from Lua
function widget:UpdateMessage(newMessage)
    if dm_handle then
        dm_handle.message = newMessage
        Spring.Echo(WIDGET_NAME .. ": Message updated to: " .. newMessage)
    end
end

-- Example of adding items to the array
function widget:AddTestItem(name, value)
    if dm_handle and dm_handle.testArray then
        table.insert(dm_handle.testArray, { name = name, value = value })
        Spring.Echo(WIDGET_NAME .. ": Added item: " .. name)
    end
end

-- Toggle RmlUi debugger - simple toggle function
function widget:ToggleDebugger()
    if dm_handle then
        dm_handle.debugMode = not dm_handle.debugMode
        
        if dm_handle.debugMode then
            RmlUi.SetDebugContext('shared')
            Spring.Echo(WIDGET_NAME .. ": RmlUi debugger enabled")
        else
            RmlUi.SetDebugContext(nil)
            Spring.Echo(WIDGET_NAME .. ": RmlUi debugger disabled")
        end
    end
end

function widget:submitted(ev)
    Spring.Echo(ev.parameters.testtext)
    Spring.Echo(ev.parameters.testselect)
end

-- 
function widget:dropDTest(selectedDD)
    if dm_handle then
        -- for idx = 1, #selectedDD do
        --     Spring.Echo(WIDGET_NAME..": dropDTest: ".." selectedDD="..type(selectedDD.unitType))
        --     Spring.Echo(WIDGET_NAME..": dropDTest: ".." selectedDD="..tostring(selectedDD.unit))
        -- end
            Spring.Echo(WIDGET_NAME..": dropDTest: ".." selectedDD.unitType="..tostring(selectedDD.unitType))
    --    Spring.Echo(WIDGET_NAME..": dropDTest 2: ".." selectedDD="..tostring(selectedDD.unitTypeDD))





        -- temp = RmlUi.Element.GetElementById(temp,'unitTypeDD')
        -- local temp = document:GetElementById('unitTypeDD')
        -- if temp then
        --     Spring.Echo(WIDGET_NAME..": populateDTest: ".." temp.tag_name="..tostring(temp.tag_name))
        --     Spring.Echo(WIDGET_NAME..": populateDTest: ".." temp.child_nodes="..tostring(#temp.child_nodes))
        --     Spring.Echo(WIDGET_NAME..": populateDTest: ".." temp.child_nodes="..tostring(temp.options))
        -- end
            -- Do something with the element, e.g., change its properties
            -- temp.inner_rml = "New content for the element"
        -- temp.first_child.inner_rml = "test"
        -- temp = RmlUi.Element.GetElementById(temp,'unitTypeDD')
        -- Spring.Echo(WIDGET_NAME..": populateDTest: ".."\n table="..TableToString(temp)) -- ..tostring(temp.unitTypeDD)

        -- temp = document:QuerySelector('#unitTypeDD')
-- Spring.Echo(WIDGET_NAME..": populateDTest: type temp ".."\n table="..TableToString(temp.inner_rml)) -- ..tostring(temp.unitTypeDD)
	    -- temp = RmlUi.Element.As.ElementTabSet(tabset)

        -- Spring.Echo('inner_rml ' .. tostring(document.parent_node.inner_rml))
        -- for i,context in ipairs(RmlUi.contexts()) do
        -- 	Spring.Echo('Context ' .. i .. ': ' .. context.name..', type root_element='..type(context.root_element))
        -- end

        -- local textareas = document:QuerySelectorAll(':first-child > body')
		-- -- Spring.Echo('Type textareas='..type(textareas))
        -- for idx = 1, #textareas do
        --     local textarea = RmlUi.Element.As.ElementFormControlTextArea(textareas[idx])
        --     -- Spring.Echo(idx..'textarea=/n'..tostring(textarea)) -- userdata
        --     local lines = textarea.value:split('\n')
        --     Spring.Echo(idx..'TableLines3=\n'..TableToString(lines))
        --     -- textarea.rows = math.min(5, #lines)
        -- end
    end
end

-- 
function widget:populateDTest()
    if dm_handle then
        -- <option value="1">Option 1</option>
        local temp = document:GetElementById('unitTypeDD')
        Spring.Echo(WIDGET_NAME..": populateDTest: "..tostring(temp.unitTypeDD).."\n table="..TableToString(temp))
        
    end
end

