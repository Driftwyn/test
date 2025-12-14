loadstring(game:HttpGet("https://raw.githubusercontent.com/Driftwyn/uiv2/refs/heads/main/Radiant%20ui"))()

local window = b:CreateWindow({
    Title   = "RYNIX HUB",
    Icon    = "rbxassetid://96216488061257",
    Theme   = "Dark",
    Keybind = Enum.KeyCode.RightControl
})

local mainTab = window:CreateTab({
    Title = "Main"
})

mainTab:CreateSection({ Title = "Auto Fishing" })

local autoFish = false

mainTab:CreateToggle({
    Title    = "Auto Get Fish (Buy Rod)",
    Desc     = "Automatically casts + catches fish.",
    Value    = false,
    Callback = function(state)
        autoFish = state
        if state then
            task.spawn(function()
                while autoFish do
                    task.wait(0.1)
                    if not autoFish then break end
                    game:GetService("ReplicatedStorage").RemoteFunctions.CastFishingRod:InvokeServer(
                        Vector3.new(-254.09, 4.037, -142.088),
                        "DefaultBait"
                    )
                    task.wait(0.1)
                    if not autoFish then break end
                    game:GetService("ReplicatedStorage").RemoteEvents.FishCaught:FireServer()
                end
            end)
        end
    end
})

mainTab:CreateSection({ Title = "Auto Hunting" })

local autoAiming = false
local autoHunt = false

mainTab:CreateToggle({
    Title    = "Auto Aiming",
    Desc     = "Automatically completes hunting minigame.",
    Value    = false,
    Callback = function(state)
        autoAiming = state
        if state then
            task.spawn(function()
                while autoAiming do
                    task.wait(0.01)
                    if not autoAiming then break end
                    game:GetService("ReplicatedStorage").RemoteEvents.GAMinigameFinished:FireServer(true)
                end
            end)
        end
    end
})

mainTab:CreateToggle({
    Title    = "Auto Hunt",
    Desc     = "Automatically shoots and captures animals.",
    Value    = false,
    Callback = function(state)
        autoHunt = state
        if state then
            task.spawn(function()
                while autoHunt do
                    task.wait(0.1)
                    if not autoHunt then return end

                    for _, animal in ipairs(workspace.Animals:GetChildren()) do
                        if not autoHunt then return end

                        if animal:GetAttribute("State") == "Free" then
                            for i = 1, 3 do
                                game.ReplicatedStorage.RemoteEvents.FireGun:FireServer(
                                    Vector3.new(-476.92, 33.27, -289.50),
                                    Vector3.new(0.46, -0.10, 0.88),
                                    animal.Name
                                )
                                task.wait(0.05)
                                if not autoHunt then return end
                            end

                            task.wait(0.3)
                            if not autoHunt then return end

                            if animal:GetAttribute("State") ~= "Free" and animal.Parent then
                                local plr = game.Players.LocalPlayer
                                if plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                    if animal.PrimaryPart then
                                        plr.Character.HumanoidRootPart.CFrame =
                                            animal.PrimaryPart.CFrame * CFrame.new(0, 0, -5)
                                    end
                                end

                                for i = 1, 10 do
                                    game.ReplicatedStorage.RemoteEvents.CaptureAnimal:FireServer(tonumber(animal.Name))
                                    task.wait(0.05)
                                    if not autoHunt then return end
                                end
                            end
                        end
                    end
                end
            end)
        end
    end
})

local miscTab = window:CreateTab({ Title = "Misc" })
miscTab:CreateSection({ Title = "ESP" })

local espEnabled = false

local function applyESP(animal)
    if not animal:IsA("Model") then return end
    if animal:FindFirstChild("ESP_HIGHLIGHT") then return end
    local part = animal:FindFirstChildWhichIsA("BasePart") or animal.PrimaryPart
    if not part then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "ESP_HIGHLIGHT"
    highlight.Adornee = part
    highlight.FillColor = Color3.fromRGB(255, 100, 100)
    highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
    highlight.FillTransparency = 0.5
    highlight.Parent = game:GetService("CoreGui")
end

miscTab:CreateToggle({
    Title = "Animal ESP",
    Desc  = "Highlights all animals with ESP.",
    Value = false,
    Callback = function(state)
        espEnabled = state
        if state then
            for _, animal in ipairs(workspace.Animals:GetChildren()) do
                applyESP(animal)
            end
            workspace.Animals.ChildAdded:Connect(function(newAnimal)
                if espEnabled then
                    task.wait(0.1)
                    applyESP(newAnimal)
                end
            end)
        else
            for _, animal in ipairs(workspace.Animals:GetChildren()) do
                if animal:FindFirstChild("ESP_HIGHLIGHT") then
                    animal.ESP_HIGHLIGHT:Destroy()
                end
            end
        end
    end
})