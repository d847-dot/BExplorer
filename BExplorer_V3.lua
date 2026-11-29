
--[[
    BExplorer V3
    Client-side Explorer
    Explorer + Properties + Search + Saved List
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local savedObjects = {}
local selectedObject = nil

local gui = Instance.new("ScreenGui")
gui.Name = "BExplorerV3"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = player:WaitForChild("PlayerGui")

local function create(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local main = create("Frame", {
    Size = UDim2.fromOffset(750, 470),
    Position = UDim2.new(0.5, -375, 0.5, -235),
    BackgroundColor3 = Color3.fromRGB(25, 25, 30),
    BorderSizePixel = 0
}, gui)

create("UICorner", {CornerRadius = UDim.new(0, 7)}, main)

local header = create("TextLabel", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(35, 35, 43),
    Text = "  BEXPLORER V3",
    TextColor3 = Color3.fromRGB(255,255,255),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamBold,
    TextSize = 15
}, main)

local search = create("TextBox", {
    Position = UDim2.fromOffset(10, 48),
    Size = UDim2.new(1, -20, 0, 30),
    BackgroundColor3 = Color3.fromRGB(43,43,51),
    TextColor3 = Color3.new(1,1,1),
    PlaceholderText = "Search...",
    Text = "",
    ClearTextOnFocus = false,
    Font = Enum.Font.Gotham,
    TextSize = 13
}, main)

local explorer = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 88),
    Size = UDim2.new(0.49, -10, 1, -140),
    BackgroundColor3 = Color3.fromRGB(31,31,37),
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    CanvasSize = UDim2.new()
}, main)

local properties = create("ScrollingFrame", {
    Position = UDim2.new(0.5, 0, 0, 88),
    Size = UDim2.new(0.5, -10, 1, -140),
    BackgroundColor3 = Color3.fromRGB(31,31,37),
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    CanvasSize = UDim2.new()
}, main)

local explorerLayout = create("UIListLayout", {
    Padding = UDim.new(0, 2)
}, explorer)

local propertyLayout = create("UIListLayout", {
    Padding = UDim.new(0, 3)
}, properties)

local status = create("TextLabel", {
    Position = UDim2.new(0, 10, 1, -43),
    Size = UDim2.new(1, -20, 0, 18),
    BackgroundTransparency = 1,
    Text = "Ready",
    TextColor3 = Color3.fromRGB(170,170,180),
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.Gotham,
    TextSize = 11
}, main)

local save = create("TextButton", {
    Position = UDim2.new(0, 10, 1, -23),
    Size = UDim2.new(0.49, -5, 0, 20),
    BackgroundColor3 = Color3.fromRGB(65,95,155),
    Text = "ADD TO SAVED LIST",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, main)

local refresh = create("TextButton", {
    Position = UDim2.new(0.5, 0, 1, -23),
    Size = UDim2.new(0.5, -10, 0, 20),
    BackgroundColor3 = Color3.fromRGB(55,55,65),
    Text = "REFRESH",
    TextColor3 = Color3.new(1,1,1),
    Font = Enum.Font.GothamBold,
    TextSize = 11
}, main)

local function clear(frame)
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("GuiObject") and child ~= explorerLayout
            and child ~= propertyLayout then
            child:Destroy()
        end
    end
end

local function row(parent, text, callback)
    local button = create("TextButton", {
        Size = UDim2.new(1, -6, 0, 23),
        BackgroundColor3 = Color3.fromRGB(43,43,51),
        TextColor3 = Color3.fromRGB(225,225,230),
        Text = text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Font = Enum.Font.Gotham,
        TextSize = 11
    }, parent)

    button.MouseButton1Click:Connect(callback)
    return button
end

local function showProperties(object)
    clear(properties)

    if not object then return end

    local fields = {
        "Name",
        "ClassName",
        "Archivable"
    }

    if object:IsA("BasePart") then
        table.insert(fields, "Anchored")
        table.insert(fields, "CanCollide")
        table.insert(fields, "Transparency")
        table.insert(fields, "Reflectance")
    end

    for _, property in ipairs(fields) do
        local success, value = pcall(function()
            return object[property]
        end)

        if success then
            row(properties, property .. " : " .. tostring(value),
                function()
                    if property ~= "Name" then return end

                    local input = Instance.new("TextBox")
                    input.Size = UDim2.new(1, -8, 0, 25)
                    input.Text = object.Name
                    input.Parent = properties

                    input.FocusLost:Connect(function()
                        if input.Text ~= "" then
                            object.Name = input.Text
                        end
                        input:Destroy()
                        showProperties(object)
                    end)
                end)
        end
    end

    properties.CanvasSize = UDim2.new(
        0, 0, 0, propertyLayout.AbsoluteContentSize.Y + 10
    )
end

local function refreshExplorer()
    clear(explorer)

    local query = string.lower(search.Text)
    local count = 0

    local function walk(parent, depth)
        for _, object in ipairs(parent:GetChildren()) do
            local matches = query == ""
                or string.find(string.lower(object.Name), query, 1, true)

            if matches then
                count += 1

                row(explorer,
                    string.rep("  ", math.min(depth, 8))
                    .. object.Name .. " [" .. object.ClassName .. "]",
                    function()
                        selectedObject = object
                        showProperties(object)
                        status.Text = object:GetFullName()
                    end
                )
            end

            walk(object, depth + 1)
        end
    end

    walk(game, 0)

    explorer.CanvasSize = UDim2.new(
        0, 0, 0, explorerLayout.AbsoluteContentSize.Y + 10
    )

    status.Text = "Objects displayed: " .. count
end

save.MouseButton1Click:Connect(function()
    if not selectedObject then
        status.Text = "Select an object first."
        return
    end

    if not selectedObject.Archivable then
        status.Text = "Object is not Archivable."
        return
    end

    local success, clone = pcall(function()
        return selectedObject:Clone()
    end)

    if success and clone then
        table.insert(savedObjects, clone)
        status.Text = "Added to temporary list: " .. #savedObjects
    else
        status.Text = "Could not clone object."
    end
end)

refresh.MouseButton1Click:Connect(refreshExplorer)
search:GetPropertyChangedSignal("Text"):Connect(refreshExplorer)

refreshExplorer()

-- Drag window
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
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
