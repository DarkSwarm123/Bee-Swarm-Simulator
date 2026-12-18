if getgenv().farmRunning then
    getgenv().farm = false
    getgenv().move = false
    task.wait(1)
end

getgenv().farmRunning = true
getgenv().farm = true
getgenv().move = true

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local UserInputService = game:GetService("UserInputService")

task.spawn(function()
    while getgenv().farmRunning do
        if UserInputService:IsKeyDown(Enum.KeyCode.W)
        or UserInputService:IsKeyDown(Enum.KeyCode.A)
        or UserInputService:IsKeyDown(Enum.KeyCode.S)
        or UserInputService:IsKeyDown(Enum.KeyCode.D)
        or UserInputService:IsKeyDown(Enum.KeyCode.Space) then

            getgenv().farm = false
            getgenv().move = false
            getgenv().farmRunning = false

            break
        end

        task.wait(0.1)
    end
end)

local ToolCollect = ReplicatedStorage.Events.ToolCollect
local ActiveCommand = ReplicatedStorage.Events.PlayerActivesCommand
local HiveCommand = ReplicatedStorage.Events.PlayerHiveCommand

local punkty = {
    Vector3.new(434.3, 96.1, -159.9),
    Vector3.new(403.1, 96.1, -160.9),
    Vector3.new(406.5, 96.1, -195.5),
    Vector3.new(438.2, 96.1, -191.9),
}

local hivePosition = Vector3.new(-113.9, 6.0, 328.9)

task.spawn(function()
    while getgenv().farm and getgenv().farmRunning do
        pcall(function()
            ToolCollect:FireServer()
        end)
        task.wait(0.7)
    end
end)

task.spawn(function()
    local i = 1

    while getgenv().move and getgenv().farmRunning do
        local char = player.Character or player.CharacterAdded:Wait()
        local humanoid = char:WaitForChild("Humanoid")
        local root = char:WaitForChild("HumanoidRootPart")

        char:PivotTo(CFrame.new(punkty[i]))
        task.wait(0.5)

        while getgenv().move and getgenv().farmRunning do
            humanoid:MoveTo(punkty[i])

            local startTime = os.clock()

            while getgenv().move and getgenv().farmRunning do
                task.wait(0.2)

                if not char.Parent then
                    break
                end

                if (root.Position - punkty[i]).Magnitude < 4 then
                    break
                end

                if os.clock() - startTime > 8 then
                    break
                end
            end

            pcall(function()
                ActiveCommand:FireServer({
                    Name = "Sprinkler Builder"
                })
            end)

            task.wait(0.2)

            local pollen = player.CoreStats.Pollen.Value
            local capacity = player.CoreStats.Capacity.Value

            if pollen >= capacity then
                char:PivotTo(CFrame.new(hivePosition))
                task.wait(1)
                HiveCommand:FireServer("ToggleHoneyMaking")

                repeat
                    task.wait(0.5)
                    pollen = player.CoreStats.Pollen.Value
                until pollen <= 0 or not getgenv().move or not getgenv().farmRunning

                task.wait(1)

                char = player.Character or player.CharacterAdded:Wait()
                humanoid = char:WaitForChild("Humanoid")
                root = char:WaitForChild("HumanoidRootPart")

                i = 1
                char:PivotTo(CFrame.new(punkty[i]))
                task.wait(1)

            else
                i = i % #punkty + 1
            end
        end
    end
end)
