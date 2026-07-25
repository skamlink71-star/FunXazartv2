local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function createESP(player)
    if player == LocalPlayer then return end

    local function setupCharacter(char)
        local rootPart = char:WaitForChild("HumanoidRootPart", 5)
        local humanoid = char:WaitForChild("Humanoid", 5)
        if not rootPart or not humanoid then return end

        local box = Drawing.new("Square")
        box.Visible = false
        box.Color = Color3.fromRGB(255, 0, 0)
        box.Thickness = 1
        box.Filled = false

        local line = Drawing.new("Line")
        line.Visible = false
        line.Color = Color3.fromRGB(255, 255, 255)
        line.Thickness = 1

        local text = Drawing.new("Text")
        text.Visible = false
        text.Color = Color3.fromRGB(255, 255, 255)
        text.Size = 14
        text.Center = true
        text.Outline = true

        local connection
        connection = RunService.RenderStepped:Connect(function()
            if not char or not char.Parent or humanoid.Health <= 0 then
                box.Visible = false
                line.Visible = false
                text.Visible = false
                if not char or not char.Parent then
                    connection:Disconnect()
                    box:Remove()
                    line:Remove()
                    text:Remove()
                end
                return
            end

            local vector, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
            if onScreen then
                local head = char:FindFirstChild("Head")
                if head then
                    local headVector = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local legVector = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, 3, 0))
                    local height = math.abs(headVector.Y - legVector.Y)
                    local width = height / 2

                    box.Size = Vector2.new(width, height)
                    box.Position = Vector2.new(vector.X - width / 2, headVector.Y)
                    box.Visible = true

                    line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    line.To = Vector2.new(vector.X, legVector.Y)
                    line.Visible = true

                    text.Text = player.Name .. " | HP: " .. math.floor(humanoid.Health)
                    text.Position = Vector2.new(vector.X, headVector.Y - 18)
                    text.Visible = true
                else
                    box.Visible = false
                    line.Visible = false
                    text.Visible = false
                end
            else
                box.Visible = false
                line.Visible = false
                text.Visible = false
            end
        end)
    end

    if player.Character then
        setupCharacter(player.Character)
    end
    player.CharacterAdded:Connect(setupCharacter)
end

for _, p in ipairs(Players:GetPlayers()) do
    createESP(p)
end

Players.PlayerAdded:Connect(createESP)
