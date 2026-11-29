
--[[
    BExplorer V2
    Own Experience Edition
    Explorer / Properties / Save Instance / World Save
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("BExplorerV2")
if old then old:Destroy() end

local savedObjects = {}
local selectedObject = nil
local currentTab = "Explorer"

local gui = Instance.new("ScreenGui")
gui.Name = "BExplorerV2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function create(class, parent, properties)
    local obj = Instance.new(class)
    for k, v in pairs(properties or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local main = create("Frame", gui, {
    Size = UDim2.fromOffset(720, 470),
    Position = UDim2.new(0.5, -360, 0.5, -235),
    BackgroundColor3 = Color3.fromRGB(23, 23, 29),
    BorderSizePixel = 0
})

create("UICorner", main, {CornerRadius = UDim.new(0, 9)})

local top = create("Frame", main, {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(32, 32, 40),
    BorderSizePixel = 0
})

create("UICorner", top, {CornerRadius = UDim.new(0, 9)})

create("TextLabel", top, {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1,
    Text = "BExplorer V2",
    TextColor3 = Color3.fromRGB(245, 245, 250),
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left
})

local close = create("TextButton", top, {
    Size = UDim2.fromOffset(38, 30),
    Position = UDim2.new(1, -45, 0, 6),
    BackgroundColor3 = Color3.fromRGB(150, 45, 55),
    Text = "X",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 14
})

create("UICorner", close, {CornerRadius = UDim.new(0, 6)})

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Draggable window
local dragging = false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

local tabs = create("Frame", main, {
    Size = UDim2.new(1, -16, 0, 38),
    Position = UDim2.fromOffset(8, 48),
    BackgroundTransparency = 1
})

local content = create("Frame", main, {
    Size = UDim2.new(1, -16, 1, -96),
    Position = UDim2.fromOffset(8, 88),
    BackgroundTransparency = 1
})

local explorerPanel = create("Frame", content, {
    Size = UDim2.new(0.65, -5, 1, 0),
    BackgroundColor3 = Color3.fromRGB(29, 29, 36),
    BorderSizePixel = 0
})

local propertiesPanel = create("Frame", content, {
    Size = UDim2.new(0.35, -5, 1, 0),
    Position = UDim2.new(0.65, 10, 0, 0),
    BackgroundColor3 = Color3.fromRGB(29, 29, 36),
    BorderSizePixel = 0
})

create("UICorner", explorerPanel, {CornerRadius = UDim.new(0, 7)})
create("UICorner", propertiesPanel, {CornerRadius = UDim.new(0, 7)})

local search = create("TextBox", explorerPanel, {
    Size = UDim2.new(1, -14, 0, 32),
    Position = UDim2.fromOffset(7, 7),
    BackgroundColor3 = Color3.fromRGB(40, 40, 49),
    PlaceholderText = "Search objects...",
    Text = "",
    TextColor3 = Color3.new(1,1,1),
    PlaceholderColor3 = Color3.fromRGB(145,145,155),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    ClearTextOnFocus = false
})

local objectList = create("ScrollingFrame", explorerPanel, {
    Size = UDim2.new(1, -14, 1, -48),
    Position = UDim2.fromOffset(7, 43),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
})

local listLayout = create("UIListLayout", objectList, {
    Padding = UDim.new(0, 3),
    SortOrder = Enum.SortOrder.LayoutOrder
})

local propertyTitle = create("TextLabel", propertiesPanel, {
    Size = UDim2.new(1, -14, 0, 35),
    Position = UDim2.fromOffset(7, 5),
    BackgroundTransparency = 1,
    Text = "Properties",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left
})

local propertyList = create("ScrollingFrame", propertiesPanel, {
    Size = UDim2.new(1, -14, 1, -45),
    Position = UDim2.fromOffset(7, 40),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new()
})

local propertyLayout = create("UIListLayout", propertyList, {
    Padding = UDim.new(0, 5)
})

local function clear(container)
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("GuiObject") and child ~= listLayout and child ~= propertyLayout then
            child:Destroy()
        end
    end
end

local function updateProperties(object)
    clear(propertyList)

    if not object then
        propertyTitle.Text = "Properties"
        return
    end

    propertyTitle.Text = object.Name

    local properties = {
        {"Name", object.Name},
        {"ClassName", object.ClassName},
        {"FullName", object:GetFullName()},
        {"Parent", object.Parent and object.Parent.Name or "nil"}
    }

    if object:IsA("BasePart") then
        table.insert(properties, {"Position", tostring(object.Position)})
        table.insert(properties, {"Size", tostring(object.Size)})
        table.insert(properties, {"Anchored", tostring(object.Anchored)})
        table.insert(properties, {"Transparency", tostring(object.Transparency)})
    elseif object:IsA("ValueBase") then
        table.insert(properties, {"Value", tostring(object.Value)})
    end

    for _, item in ipairs(properties) do
        create("TextLabel", propertyList, {
            Size = UDim2.new(1, -4, 0, 32),
            BackgroundColor3 = Color3.fromRGB(39, 39, 47),
            Text = item[1] .. ": " .. item[2],
            TextColor3 = Color3.fromRGB(215, 215, 225),
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextWrapped = true
        })
    end

    task.wait()
    propertyList.CanvasSize = UDim2.fromOffset(0, propertyLayout.AbsoluteContentSize.Y + 8)
end

local function refreshExplorer()
    clear(objectList)

    local query = string.lower(search.Text)
    local count = 0

    for _, object in ipairs(game:GetDescendants()) do
        if query == "" or string.find(string.lower(object.Name), query, 1, true) then
            count += 1

            local button = create("TextButton", objectList, {
                Size = UDim2.new(1, -4, 0, 27),
                BackgroundColor3 = Color3.fromRGB(38, 38, 47),
                Text = "  " .. object.Name .. "  [" .. object.ClassName .. "]",
                TextColor3 = Color3.fromRGB(220, 220, 230),
                Font = Enum.Font.Gotham,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = count
            })

            button.MouseButton1Click:Connect(function()
                selectedObject = object
                updateProperties(object)
            end)
        end
    end

    objectList.CanvasSize = UDim2.fromOffset(
        0,
        listLayout.AbsoluteContentSize.Y + 8
    )
end

search:GetPropertyChangedSignal("Text"):Connect(refreshExplorer)

local function makeTab(name, position)
    local button = create("TextButton", tabs, {
        Size = UDim2.fromOffset(120, 32),
        Position = UDim2.fromOffset(position, 0),
        BackgroundColor3 = Color3.fromRGB(43, 43, 53),
        Text = name,
        TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold,
        TextSize = 11
    })

    button.MouseButton1Click:Connect(function()
        currentTab = name
        statusText.Text = name .. " selected"
    end)
end

makeTab("Explorer", 0)
makeTab("Save Instance", 125)
makeTab("World Save", 250)

-- Save panel
local savePanel = create("Frame", content, {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(29, 29, 36),
    Visible = false
})

create("UICorner", savePanel, {CornerRadius = UDim.new(0, 7)})

local saveTitle = create("TextLabel", savePanel, {
    Size = UDim2.new(1, -20, 0, 40),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "SAVE INSTANCE",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left
})

local saveSelected = create("TextButton", savePanel, {
    Size = UDim2.new(1, -20, 0, 42),
    Position = UDim2.fromOffset(10, 55),
    BackgroundColor3 = Color3.fromRGB(145, 45, 55),
    Text = "SAVE SELECTED OBJECT",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 13
})

local saveAll = create("TextButton", savePanel, {
    Size = UDim2.new(1, -20, 0, 42),
    Position = UDim2.fromOffset(10, 105),
    BackgroundColor3 = Color3.fromRGB(65, 65, 85),
    Text = "SAVE WORLD (AVAILABLE SERVICES)",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 12
})

local savedList = create("ScrollingFrame", savePanel, {
    Size = UDim2.new(1, -20, 1, -205),
    Position = UDim2.fromOffset(10, 155),
    BackgroundColor3 = Color3.fromRGB(23, 23, 29),
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    CanvasSize = UDim2.new()
})

local savedLayout = create("UIListLayout", savedList, {
    Padding = UDim.new(0, 4)
})

local statusText = create("TextLabel", savePanel, {
    Size = UDim2.new(1, -20, 0, 25),
    Position = UDim2.new(0, 10, 1, -30),
    BackgroundTransparency = 1,
    Text = "Ready",
    TextColor3 = Color3.fromRGB(180, 180, 190),
    Font = Enum.Font.Gotham,
    TextSize = 11
})

local function refreshSaved()
    clear(savedList)

    for index, object in ipairs(savedObjects) do
        local row = create("Frame", savedList, {
            Size = UDim2.new(1, -5, 0, 32),
            BackgroundColor3 = Color3.fromRGB(40, 40, 49),
            LayoutOrder = index
        })

        create("TextLabel", row, {
            Size = UDim2.new(1, -70, 1, 0),
            Position = UDim2.fromOffset(7, 0),
            BackgroundTransparency = 1,
            Text = object.Name .. " [" .. object.ClassName .. "]",
            TextColor3 = Color3.new(1,1,1),
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left
        })

        local delete = create("TextButton", row, {
            Size = UDim2.fromOffset(55, 25),
            Position = UDim2.new(1, -60, 0, 3),
            BackgroundColor3 = Color3.fromRGB(130, 40, 50),
            Text = "DELETE",
            TextColor3 = Color3.new(1,1,1),
            Font = Enum.Font.GothamBold,
            TextSize = 9
        })

        delete.MouseButton1Click:Connect(function()
            table.remove(savedObjects, index)
            refreshSaved()
        end)
    end

    savedList.CanvasSize = UDim2.fromOffset(
        0,
        savedLayout.AbsoluteContentSize.Y + 8
    )
end

saveSelected.MouseButton1Click:Connect(function()
    if not selectedObject then
        statusText.Text = "Önce Explorer'dan nesne seç."
        return
    end

    if not selectedObject.Archivable then
        statusText.Text = "Bu nesne kopyalanamıyor."
        return
    end

    local ok, clone = pcall(function()
        return selectedObject:Clone()
    end)

    if ok and clone then
        table.insert(savedObjects, clone)
        refreshSaved()
        statusText.Text = "Kayıt listesine eklendi: " .. clone.Name
    else
        statusText.Text = "Nesne kopyalanamadı."
    end
end)

saveAll.MouseButton1Click:Connect(function()
    statusText.Text = "Bu LocalScript sürümünde gerçek World Save yok."
end)

local explorerButton = tabs:GetChildren()[1]
local saveButton = tabs:GetChildren()[2]
local worldButton = tabs:GetChildren()[3]

local function showExplorer()
    explorerPanel.Visible = true
    propertiesPanel.Visible = true
    savePanel.Visible = false
end

local function showSave()
    explorerPanel.Visible = false
    propertiesPanel.Visible = false
    savePanel.Visible = true
end

explorerButton.MouseButton1Click:Connect(showExplorer)
saveButton.MouseButton1Click:Connect(showSave)
worldButton.MouseButton1Click:Connect(showSave)

refreshExplorer()
print("BExplorer V2 loaded.")
