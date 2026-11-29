
-- BExplorer WORLD SAVE
-- Roblox Studio Local Plugin

assert(plugin, "BExplorer sadece Roblox Studio eklentisi olarak çalışır.")

local Selection = game:GetService("Selection")
local ServerStorage = game:GetService("ServerStorage")

local toolbar = plugin:CreateToolbar("BExplorer")
local openButton = toolbar:CreateButton(
    "BExplorer",
    "BExplorer WORLD SAVE panelini aç",
    ""
)

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Float,
    true,
    false,
    390,
    430,
    320,
    300
)

local widget = plugin:CreateDockWidgetPluginGuiAsync(
    "BExplorer_WorldSave",
    widgetInfo
)

widget.Title = "BExplorer | WORLD SAVE"

local gui = Instance.new("Frame")
gui.Size = UDim2.fromScale(1, 1)
gui.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
gui.BorderSizePixel = 0
gui.Parent = widget

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

make("UICorner", gui, {CornerRadius = UDim.new(0, 10)})

local title = make("TextLabel", gui, {
    Size = UDim2.new(1, -24, 0, 45),
    Position = UDim2.fromOffset(12, 8),
    BackgroundTransparency = 1,
    Text = "BExplorer  |  WORLD SAVE",
    TextColor3 = Color3.fromRGB(235, 235, 245),
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
})

local description = make("TextLabel", gui, {
    Size = UDim2.new(1, -24, 0, 40),
    Position = UDim2.fromOffset(12, 53),
    BackgroundTransparency = 1,
    Text = "Kendi projenin servislerini tek dosyada kaydet.",
    TextColor3 = Color3.fromRGB(160, 160, 175),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left
})

local saveButton = make("TextButton", gui, {
    Size = UDim2.new(1, -24, 0, 48),
    Position = UDim2.fromOffset(12, 105),
    BackgroundColor3 = Color3.fromRGB(145, 45, 55),
    Text = "SAVE WORLD",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = true
})
make("UICorner", saveButton, {CornerRadius = UDim.new(0, 8)})

local progressBack = make("Frame", gui, {
    Size = UDim2.new(1, -24, 0, 12),
    Position = UDim2.fromOffset(12, 170),
    BackgroundColor3 = Color3.fromRGB(48, 48, 58),
    BorderSizePixel = 0
})
make("UICorner", progressBack, {CornerRadius = UDim.new(1, 0)})

local progressFill = make("Frame", progressBack, {
    Size = UDim2.fromScale(0, 1),
    BackgroundColor3 = Color3.fromRGB(210, 65, 75),
    BorderSizePixel = 0
})
make("UICorner", progressFill, {CornerRadius = UDim.new(1, 0)})

local status = make("TextLabel", gui, {
    Size = UDim2.new(1, -24, 0, 28),
    Position = UDim2.fromOffset(12, 192),
    BackgroundTransparency = 1,
    Text = "Hazır.",
    TextColor3 = Color3.fromRGB(220, 220, 230),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
})

local details = make("TextLabel", gui, {
    Size = UDim2.new(1, -24, 0, 60),
    Position = UDim2.fromOffset(12, 224),
    BackgroundTransparency = 1,
    Text = "Nesne sayısı: 0\nTahmini boyut: 0 MB\nKayıt: Bekliyor",
    TextColor3 = Color3.fromRGB(165, 165, 180),
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
})

local note = make("TextLabel", gui, {
    Size = UDim2.new(1, -24, 0, 105),
    Position = UDim2.fromOffset(12, 300),
    BackgroundTransparency = 1,
    Text = "WORLD SAVE servisleri:\nWorkspace, ReplicatedStorage, ServerStorage,\nServerScriptService, StarterGui, StarterPack,\nStarterPlayer, Lighting, SoundService, Teams.\n\nDosya kaydetme konumunu Studio penceresinden seç.",
    TextColor3 = Color3.fromRGB(130, 130, 145),
    TextSize = 11,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top
})

local services = {
    "Workspace",
    "ReplicatedStorage",
    "ServerStorage",
    "ServerScriptService",
    "StarterGui",
    "StarterPack",
    "StarterPlayer",
    "Lighting",
    "SoundService",
    "Teams"
}

local busy = false

local function setProgress(value)
    progressFill.Size = UDim2.fromScale(
        math.clamp(value, 0, 1),
        1
    )
end

local function getObjectCount(root)
    return #root:GetDescendants() + 1
end

local function saveWorld()
    if busy then return end
    busy = true
    saveButton.Active = false
    saveButton.Text = "SAVING..."

    local temp = Instance.new("Folder")
    temp.Name = "BExplorer_World"
    temp.Archivable = true

    local total = 0
    local copied = 0
    local skipped = 0
    local estimatedObjects = 0

    local sourceServices = {}

    for _, serviceName in ipairs(services) do
        local ok, service = pcall(function()
            return game:GetService(serviceName)
        end)

        if ok and service then
            table.insert(sourceServices, service)

            for _, child in ipairs(service:GetChildren()) do
                if child.Archivable then
                    total += 1
                    estimatedObjects += getObjectCount(child)
                else
                    skipped += 1
                end
            end
        end
    end

    if total == 0 then
        status.Text = "Kaydedilecek nesne bulunamadı."
        temp:Destroy()
        busy = false
        saveButton.Active = true
        saveButton.Text = "SAVE WORLD"
        return
    end

    local estimateMB = estimatedObjects * 0.0015

    details.Text = string.format(
        "Nesne sayısı: %d\nTahmini boyut: %.2f MB\nKayıt: Hazırlanıyor",
        estimatedObjects,
        estimateMB
    )

    local success, err = pcall(function()
        for _, service in ipairs(sourceServices) do
            local serviceFolder = Instance.new("Folder")
            serviceFolder.Name = service.Name
            serviceFolder.Parent = temp

            for _, child in ipairs(service:GetChildren()) do
                if child.Archivable then
                    local cloneOK, cloned = pcall(function()
                        return child:Clone()
                    end)

                    if cloneOK and cloned then
                        cloned.Parent = serviceFolder
                    else
                        skipped += 1
                    end

                    copied += 1
                    setProgress(copied / total)

                    status.Text = string.format(
                        "Hazırlanıyor: %d / %d",
                        copied,
                        total
                    )

                    task.wait()
                end
            end
        end

        temp.Parent = ServerStorage
        Selection:Set({temp})

        status.Text = "Studio kayıt penceresi açılıyor..."

        plugin:PromptSaveSelectionAsync("BExplorer_World.rbxm")
    end)

    Selection:Set({})
    temp:Destroy()

    if success then
        setProgress(1)
        status.Text = "Kayıt penceresi tamamlandı."
        details.Text = string.format(
            "Nesne sayısı: %d\nTahmini boyut: %.2f MB\nAtlanan nesne: %d\nKayıt penceresi kapandı.",
            estimatedObjects,
            estimateMB,
            skipped
        )
    else
        status.Text = "Hata: " .. tostring(err)
    end

    busy = false
    saveButton.Active = true
    saveButton.Text = "SAVE WORLD"
end

saveButton.MouseButton1Click:Connect(saveWorld)

openButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)

widget.Enabled = true
