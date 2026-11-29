
-- BExplorer v1.0
-- PC Edition | Dark Dex Inspired
-- LocalScript > StarterPlayerScripts

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "BExplorer"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local bg = Color3.fromRGB(25,26,30)
local panel = Color3.fromRGB(34,35,40)
local blue = Color3.fromRGB(65,125,220)
local white = Color3.fromRGB(230,230,235)
local grey = Color3.fromRGB(155,160,170)

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(obj)
    make("UICorner",obj,{CornerRadius=UDim.new(0,5)})
end

local main = make("Frame",gui,{
    Size=UDim2.fromOffset(850,520),
    Position=UDim2.new(.5,-425,.5,-260),
    BackgroundColor3=bg,
    BorderSizePixel=0
})
round(main)

make("UIStroke",main,{
    Color=Color3.fromRGB(65,68,78),
    Thickness=1
})

local top = make("Frame",main,{
    Size=UDim2.new(1,0,0,42),
    BackgroundColor3=panel,
    BorderSizePixel=0
})

make("TextLabel",top,{
    Size=UDim2.new(1,-100,1,0),
    Position=UDim2.fromOffset(14,0),
    BackgroundTransparency=1,
    Text="BEXPLORER  |  v1.0",
    TextColor3=white,
    Font=Enum.Font.GothamBold,
    TextSize=15,
    TextXAlignment=Enum.TextXAlignment.Left
})

local close = make("TextButton",top,{
    Size=UDim2.fromOffset(38,30),
    Position=UDim2.new(1,-43,0,6),
    Text="X",
    BackgroundColor3=Color3.fromRGB(95,40,45),
    TextColor3=white,
    Font=Enum.Font.GothamBold,
    TextSize=14,
    BorderSizePixel=0
})
round(close)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local search = make("TextBox",main,{
    Position=UDim2.fromOffset(12,53),
    Size=UDim2.new(1,-24,0,34),
    BackgroundColor3=panel,
    TextColor3=white,
    PlaceholderColor3=grey,
    PlaceholderText="Search instances...",
    Text="",
    Font=Enum.Font.Gotham,
    TextSize=13,
    ClearTextOnFocus=false,
    BorderSizePixel=0
})
round(search)

local left = make("Frame",main,{
    Position=UDim2.fromOffset(12,96),
    Size=UDim2.new(.49,-8,1,-108),
    BackgroundColor3=panel,
    BorderSizePixel=0
})
round(left)

local right = make("Frame",main,{
    Position=UDim2.new(.49,4,0,96),
    Size=UDim2.new(.51,-16,1,-108),
    BackgroundColor3=panel,
    BorderSizePixel=0
})
round(right)

local function title(parent,text)
    make("TextLabel",parent,{
        Size=UDim2.new(1,0,0,30),
        BackgroundTransparency=1,
        Text="   "..text,
        TextColor3=white,
        Font=Enum.Font.GothamBold,
        TextSize=13,
        TextXAlignment=Enum.TextXAlignment.Left
    })
end

title(left,"EXPLORER")
title(right,"PROPERTIES")

local tree = make("ScrollingFrame",left,{
    Position=UDim2.fromOffset(5,32),
    Size=UDim2.new(1,-10,1,-37),
    BackgroundTransparency=1,
    BorderSizePixel=0,
    ScrollBarThickness=4,
    AutomaticCanvasSize=Enum.AutomaticSize.Y,
    CanvasSize=UDim2.new()
})

make("UIListLayout",tree,{
    Padding=UDim.new(0,2),
    SortOrder=Enum.SortOrder.LayoutOrder
})

local properties = make("ScrollingFrame",right,{
    Position=UDim2.fromOffset(7,32),
    Size=UDim2.new(1,-14,1,-39),
    BackgroundTransparency=1,
    BorderSizePixel=0,
    ScrollBarThickness=4,
    AutomaticCanvasSize=Enum.AutomaticSize.Y,
    CanvasSize=UDim2.new()
})

local propertyLayout = make("UIListLayout",properties,{
    Padding=UDim.new(0,5)
})

local selected

local function clear(frame)
    for _,v in ipairs(frame:GetChildren()) do
        if v:IsA("GuiObject") and not v:IsA("UIListLayout") then
            v:Destroy()
        end
    end
end

local function addProperty(name,value)
    local row=make("Frame",properties,{
        Size=UDim2.new(1,-4,0,39),
        BackgroundColor3=bg,
        BorderSizePixel=0
    })
    round(row)

    make("TextLabel",row,{
        Position=UDim2.fromOffset(8,0),
        Size=UDim2.new(.42,-5,1,0),
        BackgroundTransparency=1,
        Text=name,
        TextColor3=grey,
        Font=Enum.Font.Gotham,
        TextSize=11,
        TextXAlignment=Enum.TextXAlignment.Left
    })

    make("TextLabel",row,{
        Position=UDim2.new(.42,0,0,0),
        Size=UDim2.new(.58,-8,1,0),
        BackgroundTransparency=1,
        Text=tostring(value),
        TextColor3=white,
        Font=Enum.Font.Gotham,
        TextSize=11,
        TextWrapped=true,
        TextXAlignment=Enum.TextXAlignment.Left
    })
end

local function showProperties(obj)
    selected=obj
    clear(properties)

    addProperty("Name",obj.Name)
    addProperty("ClassName",obj.ClassName)
    addProperty("FullName",obj:GetFullName())
    addProperty("Parent",obj.Parent and obj.Parent.Name or "nil")

    if obj:IsA("BasePart") then
        addProperty("Position",obj.Position)
        addProperty("Size",obj.Size)
        addProperty("Anchored",obj.Anchored)
        addProperty("CanCollide",obj.CanCollide)
        addProperty("Transparency",obj.Transparency)
        addProperty("Material",obj.Material.Name)
    elseif obj:IsA("ValueBase") then
        addProperty("Value",obj.Value)
    elseif obj:IsA("GuiObject") then
        addProperty("Visible",obj.Visible)
        addProperty("Size",obj.Size)
    end
end

local instances={}

local function refresh()
    clear(tree)
    table.clear(instances)

    for _,obj in ipairs(game:GetDescendants()) do
        table.insert(instances,obj)
    end

    local query=string.lower(search.Text)
    local count=0

    for _,obj in ipairs(instances) do
        if query=="" or string.find(string.lower(obj.Name),query,1,true) then
            count=count+1

            local button=make("TextButton",tree,{
                Size=UDim2.new(1,-5,0,25),
                BackgroundColor3=bg,
                Text="  "..obj.Name.."  ["..obj.ClassName.."]",
                TextColor3=white,
                TextSize=11,
                Font=Enum.Font.Gotham,
                TextXAlignment=Enum.TextXAlignment.Left,
                BorderSizePixel=0,
                LayoutOrder=count
            })
            round(button)

            button.MouseButton1Click:Connect(function()
                for _,b in ipairs(tree:GetChildren()) do
                    if b:IsA("TextButton") then
                        b.BackgroundColor3=bg
                    end
                end
                button.BackgroundColor3=blue
                showProperties(obj)
            end)
        end
    end
end

search:GetPropertyChangedSignal("Text"):Connect(refresh)

-- PC window dragging
local dragging=false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=true
        dragStart=input.Position
        startPosition=main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType==Enum.UserInputType.MouseMovement then
        local delta=input.Position-dragStart
        main.Position=UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 then
        dragging=false
    end
end)

refresh()
print("BExplorer v1.0 loaded!")
