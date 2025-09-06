local promptRet = {}

local useStudio
local runService = game:GetService("RunService")
local coreGui = game:GetService('CoreGui')
local tweenService = game:GetService('TweenService')

-- Detect if running in Studio
useStudio = runService:IsStudio()

local fin = false
local debounce = false

local function open(prompt)
    debounce = true
    
    -- Set prompt size
    prompt.Policy.Size = UDim2.new(0, 400, 0, 120)
    
    -- Set initial transparency for visual elements
    local elements = {
        prompt.Policy,
        prompt.Policy.Shadow.Image,
        prompt.Policy.Title,
        prompt.Policy.Notice,
        prompt.Policy.Actions.Primary,
        prompt.Policy.Actions.Primary.Title,
        prompt.Policy.Actions.Primary.Shadow,
        prompt.Policy.Actions.Secondary.Title,
    }
    
    for _, element in ipairs(elements) do
        if element then
            element.BackgroundTransparency = 1
            if element:FindFirstChild("Text") then
                element.TextTransparency = 1
            end
        end
    end
    
    -- Show the prompt
    prompt.Policy.Visible = true
    prompt.Enabled = true
    
    -- Animate the prompt appearing
    tweenService:Create(prompt.Policy, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
    tweenService:Create(prompt.Policy.Shadow.Image, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageTransparency = 0.6}):Play()
    tweenService:Create(prompt.Policy, TweenInfo.new(0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Size = UDim2.new(0, 463, 0, 150)}):Play()
    
    task.wait(0.15)

    -- Animate title and notice
    tweenService:Create(prompt.Policy.Title, TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
    task.wait(0.03)
    tweenService:Create(prompt.Policy.Notice, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0.5}):Play()

    task.wait(0.15)

    -- Animate primary action button
    tweenService:Create(prompt.Policy.Actions.Primary, TweenInfo.new(0.6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 0.3}):Play()
    tweenService:Create(prompt.Policy.Actions.Primary.Title, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0.2}):Play()
    tweenService:Create(prompt.Policy.Actions.Primary.Shadow, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageTransparency = 0.7}):Play()

    task.wait(5)

    if not fin then
        -- Animate secondary title
        tweenService:Create(prompt.Policy.Actions.Secondary.Title, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0.6}):Play()
        debounce = false
    end
end

local function close(prompt)
    debounce = true

    -- Animate closing
    tweenService:Create(prompt.Policy, TweenInfo.new(0.3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, 400, 0, 110)}):Play()
    tweenService:Create(prompt.Policy.Title, TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 1}):Play()
    tweenService:Create(prompt.Policy.Notice, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 1}):Play()
    tweenService:Create(prompt.Policy.Actions.Secondary.Title, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 1}):Play()

    local elementsToFade = {
        prompt.Policy.Actions.Primary,
        prompt.Policy.Actions.Primary.Title,
        prompt.Policy.Actions.Primary.Shadow,
    }
    
    for _, el in ipairs(elementsToFade) do
        tweenService:Create(el, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
        if el:FindFirstChild("Text") then
            tweenService:Create(el, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 1}):Play()
        end
    end

    -- Fade background
    tweenService:Create(prompt.Policy, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
    tweenService:Create(prompt.Policy.Shadow.Image, TweenInfo.new(0.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageTransparency = 1}):Play()

    task.wait(1)

    -- Destroy prompt
    prompt:Destroy()
    fin = true
end

function promptRet.create(title, description, primary, secondary, callback)
    local promptAsset = useStudio and script.Parent:FindFirstChild('WarningPrompt') or game:GetObjects("rbxassetid://76963332287827")[1]

    promptAsset.Enabled = false

    -- Set parent to appropriate container
    if gethui then
        promptAsset.Parent = gethui()
    elseif syn and syn.protect_gui then
        syn.protect_gui(promptAsset)
        promptAsset.Parent = coreGui
    elseif not useStudio and coreGui:FindFirstChild("RobloxGui") then
        promptAsset.Parent = coreGui:FindFirstChild("RobloxGui")
    else
        promptAsset.Parent = coreGui
    end

    -- Disable other instances
    if gethui then
        for _, Interface in ipairs(gethui():GetChildren()) do
            if Interface.Name == promptAsset.Name and Interface ~= promptAsset then
                Interface.Enabled = false
                Interface.Name = "Prompt-Old"
            end
        end
    elseif not useStudio then
        for _, Interface in ipairs(coreGui:GetChildren()) do
            if Interface.Name == promptAsset.Name and Interface ~= promptAsset then
                Interface.Enabled = false
                Interface.Name = "Prompt-Old"
            end
        end
    end

    -- Set text
    promptAsset.Policy.Title.Text = title
    promptAsset.Policy.Notice.Text = description
    promptAsset.Policy.Actions.Primary.Title.Text = primary
    promptAsset.Policy.Actions.Secondary.Title.Text = secondary
    
    -- Button handlers
    promptAsset.Policy.Actions.Primary.Interact.MouseButton1Click:Connect(function()
        close(promptAsset)
        if callback then callback(true) end
    end)

    promptAsset.Policy.Actions.Secondary.Interact.MouseButton1Click:Connect(function()
        close(promptAsset)
        if callback then callback(false) end
    end)

    -- Animate button hover effects
    promptAsset.Policy.Actions.Primary.Interact.MouseEnter:Connect(function()
        if debounce then return end
        tweenService:Create(promptAsset.Policy.Actions.Primary, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
        tweenService:Create(promptAsset.Policy.Actions.Primary.Title, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
        tweenService:Create(promptAsset.Policy.Actions.Primary.Shadow, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageTransparency = 0.45}):Play()
    end)

    promptAsset.Policy.Actions.Primary.Interact.MouseLeave:Connect(function()
        if debounce then return end
        tweenService:Create(promptAsset.Policy.Actions.Primary, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = 0.2}):Play()
        tweenService:Create(promptAsset.Policy.Actions.Primary.Title, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0.2}):Play()
        tweenService:Create(promptAsset.Policy.Actions.Primary.Shadow, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageTransparency = 0.7}):Play()
    end)

    promptAsset.Policy.Actions.Secondary.Interact.MouseEnter:Connect(function()
        if debounce then return end
        tweenService:Create(promptAsset.Policy.Actions.Secondary.Title, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0.3}):Play()
    end)

    promptAsset.Policy.Actions.Secondary.Interact.MouseLeave:Connect(function()
        if debounce then return end
        tweenService:Create(promptAsset.Policy.Actions.Secondary.Title, TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextTransparency = 0.6}):Play()
    end)

    task.wait(0.5)

    -- Start opening animation
    task.spawn(open, promptAsset)
end

return promptRet