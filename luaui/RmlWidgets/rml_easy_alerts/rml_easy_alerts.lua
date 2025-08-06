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
    events = {{value="created",text="Created"},{value="finished",text="Finished"},{value="idle",text="Idle"},{value="destroyed",text="Destroyed"},{value="los",text="Line Of Sight"},{value="thresholdHP",text="Threshold HP"},{value="taken",text="Taken"},{value="given",text="Given"},{value="damaged",text="Damaged"},{value="loaded",text="Loaded"},{value="stockpile",text="Stockpile"}},
    eventRules = {{value="sharedAlerts",text="Shared"},{value="priority",text="Priority"},{value="reAlertSec",text="Re-Alert Wait Seconds"},{value="maxAlerts",text="Max Per Game"},{value="alertDelay",text="Alert Delay"},{value="maxQueueTime",text="Max Queue Seconds"},{value="alertSound",text="Alert Sound"},{value="mark",text="Mark to Me"},{value="ping",text="Ping To All"},{value="messageTo",text="Message Who"},{value="messageTxt",text="Message Text"},{value="threshMinPerc",text="Threshold Min Percent"}}, -- 
    unitTypes = {{value="commander",text="Commander"},{value="constructor",text="Constructor"},{value="factory",text="Factory All"},{value="factoryT1",text="Factory T1"},{value="factoryT2",text="Factory T2"},{value="factoryT3",text="Factory T3"},{value="rezBot",text="RezBot"},{value="mex",text="Mex All"},{value="mexT1",text="Mex T1"},{value="mexT2",text="Mex T2"},{value="energyGen",text="Energy Gen All"},{value="energyGenT1",text="Energy Gen T1"},{value="energyGenT2",text="Energy Gen T2"},{value="radar",text="Radar"},{value="nuke",text="Nuke"},{value="antiNuke",text="AntiNuke"},{value="allMobileUnits",text="Mobile All"},{value="unitsT1",text="Mobile T1"},{value="unitsT2",text="Mobile T2"},{value="unitsT3",text="Mobile T3"},{value="hoverUnits",text="Hover All"},{value="waterUnits",text="Water All"},{value="waterT1",text="Water T1"},{value="waterT2",text="Water T2"},{value="waterT3",text="Water T3"},{value="groundUnits",text="Mobile Ground All"},{value="groundT1",text="Mobile Ground T1"},{value="groundT2",text="Mobile Ground T2"},{value="groundT3",text="Mobile Ground T3"},{value="airUnits",text="Air All"},{value="airT1",text="Air T1"},{value="airT2",text="Air T2"},{value="airT3",text="Air T3"},{value="LRPC",text="Long Range Plasma Cannon"},{value="RFLRPC",text="LOL-Cannon"}}
}


local myCommanderRules = {thresholdHP = {reAlertSec=60, mark="Com In Danger", alertSound="sounds/commands/cmd-selfd.wav", threshMinPerc=.6, priority=0}} -- damaged = {reAlertSec=30} Towards the end of games there's a lot of damage, so I recommend using "thresholdHP" for the few units you care about -- will sound alert when Commander idle/15 secs, (re)damaged once per 30 seconds (unlimited), and when damage causes HP to be under x%
local myConstructorRules = {idle = {sharedAlerts=true, reAlertSec=60, mark="Con Idle", alertDelay=.1}, destroyed = {mark="Con Lost"}, given = {mark="Con Given"}}
local myFactoryRules = {idle = {sharedAlerts=true, reAlertSec=60, mark="Idle Factory", alertDelay=.1}}
local myRezBotRules = {idle = {sharedAlerts=true, reAlertSec=60, alertDelay=.1, messageTo="me",messageTxt="RezBot Idle"}}
local myMexRules = {destroyed = {reAlertSec=5, mark="Mex Lost"}, taken = {mark="Mex Taken"}}
local myRadarRules = {destroyed = {mark="Radar Lost"}}
local myNukeRules = {stockpile = {mark="Nuke Ready", alertSound="sounds/commands/cmd-selfd.wav"}}
-- More Unit Types:
local myEnergyGenT2Rules = {}; local myAntiNukeRules = {}; local myFactoryT1Rules = {}; local myFactoryT2Rules = {}; local myFactoryT3Rules = {}; local myMexT1Rules = {}; local myMexT2Rules = {}; local myEnergyGenRules = {}; local myEnergyGenT1Rules = {}; local myAllMobileUnitsRules = {}; local myUnitsT1Rules = {}; local myUnitsT2Rules = {}; local myUnitsT3Rules = {}; local myHoverUnitsRules = {}; local myWaterUnitsRules = {}; local myWaterT1Rules = {}; local myWaterT2Rules = {}; local myWaterT3Rules = {}; local myGroundUnitsRules = {}; local myGroundT1Rules = {}; local myGroundT2Rules = {}; local myGroundT3Rules = {}; local myAirUnitsRules = {}; local myAirT1Rules = {}; local myAirT2Rules = {}; local myAirT3Rules = {}
local trackMyTypesRules = {commander = myCommanderRules, constructor = myConstructorRules, factory = myFactoryRules, rezBot = myRezBotRules,	mex = myMexRules, energyGenT2 = myEnergyGenT2Rules,radar = myRadarRules, nuke = myNukeRules, antiNuke = myAntiNukeRules, factoryT1 = myFactoryT1Rules, factoryT2 = myFactoryT2Rules, factoryT3 = myFactoryT3Rules, mexT1 = myMexT1Rules, mexT2 = myMexT2Rules, energyGen = myEnergyGenRules, energyGenT1 = myEnergyGenT1Rules, allMobileUnits = myAllMobileUnitsRules, unitsT1 = myUnitsT1Rules, unitsT2 = myUnitsT2Rules, unitsT3 = myUnitsT3Rules, hoverUnits = myHoverUnitsRules, waterUnits = myWaterUnitsRules, waterT1 = myWaterT1Rules, waterT2 = myWaterT2Rules, waterT3 = myWaterT3Rules, groundUnits = myGroundUnitsRules, groundT1 = myGroundT1Rules, groundT2 = myGroundT2Rules, groundT3 = myGroundT3Rules, airUnits = myAirUnitsRules, airT1 = myAirT1Rules, airT2 = myAirT2Rules, airT3 = myAirT3Rules}

local events = {{value="created"},{value="finished"},{value="idle"},{value="destroyed"},{value="los"},{value="thresholdHP"},{value="taken"},{value="given"},{value="damaged"},{value="loaded"},{value="stockpile"}}
local rules = {{value="sharedAlerts"},{value="priority"},{value="reAlertSec"},{value="maxAlerts"},{value="alertDelay"},{value="maxQueueTime"},{value="alertSound"},{value="mark"},{value="ping"},{value="messageTo"},{value="messageTxt"},{value="threshMinPerc"}}

local unitTypes = {{value="commander"},{value="constructor"},{value="factory"},{value="factoryT1"},{value="factoryT2"},{value="factoryT3"},{value="rezBot"},{value="mex"},{value="mexT1"},{value="mexT2"},{value="energyGen"},{value="energyGenT1"},{value="energyGenT2"},{value="radar"},{value="nuke"},{value="antiNuke"},{value="allMobileUnits"},{value="unitsT1"},{value="unitsT2"},{value="unitsT3"},{value="hoverUnits"},{value="waterUnits"},{value="waterT1"},{value="waterT2"},{value="waterT3"},{value="groundUnits"},{value="groundT1"},{value="groundT2"},{value="groundT3"},{value="airUnits"},{value="airT1"},{value="airT2"},{value="airT3"},{value="LRPC"},{value="RFLRPC"}}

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
function widget:dropDTest(event)
    -- Spring.Echo(event.parameters.unitType)
    -- Spring.Echo(event.parameters.event)
    -- Spring.Echo(event.parameters.eventRule)
    Spring.Echo(TableToString(event.parameters))
    
end

-- 
function widget:populateDTest()
    if dm_handle then
        -- <option value="1">Option 1</option>
        local temp = document:GetElementById('unitTypeDD')
        Spring.Echo(WIDGET_NAME..": populateDTest: "..tostring(temp.unitTypeDD).."\n table="..TableToString(temp))
        
    end
end

