

function widget:GetInfo()
  return {
    name      = "MineField",
    desc      = "MineField",
    author    = "You",
    date      = "2025",
    license   = "MIT",
    layer     = 0,
    enabled   = true,
  }
end

local document = nil
local rmlFile = "LuaUI/RmlWidgets/MineField/MineField.rml"


local screenSizeX, screenSizeY
local AreaPlacementToolState = 0
local AreaStartPositionX = nil
local AreaStartPositionZ = nil

local buttonPosX
local buttonPosY
local dm




function MineFieldButtonFunction()

  Spring.Echo("Beginning Placement")
  AreaPlacementToolState = 1

end

local function beginAreaPlacement()

  -- AreaPlacementToolState = 2
  -- local desc, pos = Spring.TraceScreenRay(mouseX, mouseY, true)
  -- if desc == nil then
  --   return
  -- end
      
        

end




local function setupVars()
  
  screenSizeX, screenSizeY  = Spring.GetWindowGeometry()
  buttonPosX = screenSizeX * 0.7  .. "px"
  buttonPosY = screenSizeY - 70 .. "px"

  dm = {
    buttonPosX = buttonPosX,
    buttonPosY = buttonPosY,
    MineFieldButtonFunction = MineFieldButtonFunction,
  }


end


local function setupUI()
  if not RmlUi then
    Spring.Echo("RmlUi not available")
    return
  end
  RmlUi.LoadFontFace("fonts/FreeSansBold.otf")
  widget.rmlContext = RmlUi.CreateContext("simple_ui_context")  

    local dmHandle = widget.rmlContext:OpenDataModel("datamodel", dm)
  if not dmHandle then
    Spring.Echo("Failed to open RmlUi data model")
    return
  end
  document = widget.rmlContext:LoadDocument(rmlFile, widget)
  if not document then
    Spring.Echo("Failed to load RML document:", rmlFile)
    return
  end
  document:Show()  
end

function widget:Initialize()

  setupVars()
  setupUI()

end


function widget:MousePress(mouseX, mouseY, button)

    if AreaPlacementToolState == 0 then
      return
    end
    
    if AreaPlacementToolState == 1 and button == 1 then
      beginAreaPlacement()
    end

    Spring.Echo(button)

end


function widget:Shutdown()
  if document then
    document:Close()
  end
  if widget.rmlContext then
    RmlUi.RemoveContext("simple_ui_context")
  end
end

function widget:DrawWorld()
  
  if WG.DrawUnitShapeGL4 then
    


  end
end



function widget:Layout()
  if widget.rmlContext then
    widget.rmlContext:Update()
    widget.rmlContext:Render()
  end
end
