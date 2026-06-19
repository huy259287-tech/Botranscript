-- Blox Fruit Delta X Script - Auto Farm All (Rương, Trái, Berry, Takakuri V2, Hop Server)
-- Tác giả: Minh Hoang bằng sáng chế mod
-- Hướng dẫn: Copy link raw GitHub vào Delta X và Execute.

local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/YourUsername/YourRepo/main/DeltaX_Library.lua"))()
local Window = Library:CreateWindow("Blox Fruit - Auto All")

-- Khởi tạo biến toàn cục
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local AutoCollect = false
local AutoFruit = false
local AutoBerry = false
local AutoTakakuri = false
local AutoHop = false
local CurrentTarget = nil

-- Hàm kiểm tra Takakuri V2 trong server
local function CheckTakakuriV2()
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v.Name:find("Takakuri") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
            local v2 = v:FindFirstChild("V2")
            if v2 and v2.Value == true then
                return v
            end
        end
    end
    return nil
end

-- Hàm kiểm tra Trái Ác Quỷ
local function CheckFruit()
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Tool") and v:IsA("Model") and v:FindFirstChild("Handle") and v.Name:find("Fruit") then
            return v
        end
    end
    return nil
end

-- Hàm kiểm tra Berry
local function CheckBerry()
    for _, v in pairs(Workspace:GetChildren()) do
        if v:IsA("Part") and v.Name == "Berry" then
            return v
        end
    end
    return nil
end

-- Hàm di chuyển đến mục tiêu
local function TeleportTo(target)
    if not target then return end
    local pos = target.Position
    LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(pos)
    wait(0.5)
end

-- Hàm thu thập (tương tác)
local function Collect(target)
    if not target then return end
    TeleportTo(target)
    wait(0.3)
    fireclickdetector(target:FindFirstChild("ClickDetector") or target.Parent:FindFirstChild("ClickDetector"))
end

-- Hàm đánh Takakuri V2
local function FightTakakuri(takakuri)
    if not takakuri then return end
    TeleportTo(takakuri.HumanoidRootPart)
    wait(0.5)
    local args = {
        [1] = takakuri
    }
    game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Attack"):FireServer(unpack(args))
    -- Lặp đánh cho đến khi chết
    while takakuri and takakuri.Humanoid.Health > 0 do
        wait(0.5)
        game:GetService("ReplicatedStorage").Remotes:FindFirstChild("Attack"):FireServer(unpack(args))
    end
end

-- Hàm hop server (tìm server có Takakuri V2, Trái, Berry)
local function HopServer()
    local Servers = {}
    for _, v in pairs(game:GetService("HttpService"):JSONDecode(game:HttpGetAsync("https://games.roblox.com/v1/games/2753915549/servers/Public?limit=100"))) do
        if v.playing < v.maxPlayers then
            table.insert(Servers, v.id)
        end
    end
    if #Servers > 0 then
        local randomServer = Servers[math.random(1, #Servers)]
        game:GetService("TeleportService"):TeleportToPlaceInstance(2753915549, randomServer, LocalPlayer)
    end
end

-- Auto thu thập rương
local function AutoCollectRuang()
    while AutoCollect do
        wait(1)
        local chests = Workspace:FindFirstChild("Chests")
        if chests then
            for _, chest in pairs(chests:GetChildren()) do
                if chest:IsA("Model") and chest:FindFirstChild("ClickDetector") then
                    Collect(chest)
                    break
                end
            end
        end
    end
end

-- Auto trái ác quỷ
local function AutoCollectFruit()
    while AutoFruit do
        wait(2)
        local fruit = CheckFruit()
        if fruit then
            Collect(fruit)
        else
            AutoHop = true
        end
    end
end

-- Auto berry
local function AutoCollectBerry()
    while AutoBerry do
        wait(2)
        local berry = CheckBerry()
        if berry then
            Collect(berry)
        else
            AutoHop = true
        end
    end
end

-- Auto đánh Takakuri V2
local function AutoFightTakakuri()
    while AutoTakakuri do
        wait(3)
        local takakuri = CheckTakakuriV2()
        if takakuri then
            FightTakakuri(takakuri)
        else
            AutoHop = true
        end
    end
end

-- Hop server tự động
local function AutoHopServer()
    while AutoHop do
        wait(5)
        if not CheckTakakuriV2() and not CheckFruit() and not CheckBerry() then
            HopServer()
            wait(10)
        end
    end
end

-- Tạo tab và nút bật tắt
local MainTab = Window:CreateTab("Main")
MainTab:CreateToggle("Auto Thu Rương", function(state)
    AutoCollect = state
    if state then
        coroutine.wrap(AutoCollectRuang)()
    end
end)

MainTab:CreateToggle("Auto Trái Ác Quỷ", function(state)
    AutoFruit = state
    if state then
        coroutine.wrap(AutoCollectFruit)()
    end
end)

MainTab:CreateToggle("Auto Berry", function(state)
    AutoBerry = state
    if state then
        coroutine.wrap(AutoCollectBerry)()
    end
end)

MainTab:CreateToggle("Auto Đánh Takakuri V2", function(state)
    AutoTakakuri = state
    if state then
        coroutine.wrap(AutoFightTakakuri)()
    end
end)

MainTab:CreateToggle("Auto Hop Server (khi không có Takakuri/Fruit/Berry)", function(state)
    AutoHop = state
    if state then
        coroutine.wrap(AutoHopServer)()
    end
end)

-- Ghi chú: Script tự động bật lại sau khi hop server nhờ vòng lặp chạy liên tục.
print("Script đã tải thành công! Bật các tính năng cần dùng.")