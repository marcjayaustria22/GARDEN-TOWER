

if debugX then
    warn('Initializing Rayfield')
end

local function getService(name)
    local service = game:GetService(name)
    return if cloneref then cloneref(service) else service
end


local function loadWithTimeout(url: string, timeout: number?): ...any
    assert(type(url) == "string", "Expected string, got " .. type(url))
    timeout = timeout or 5
    local requestCompleted = false
    local success, result = false, nil

    local requestThread = task.spawn(function()
        local fetchSuccess, fetchResult = pcall(game.HttpGet, game, url)
        if not fetchSuccess or #fetchResult == 0 then
            if #fetchResult == 0 then
                fetchResult = "Empty response"
            end
            success, result = false, fetchResult
            requestCompleted = true
            return
        end
        local content = fetchResult
        local execSuccess, execResult = pcall(function()
            return loadstring(content)()
        end)
        success, result = execSuccess, execResult
        requestCompleted = true
    end)

    local timeoutThread = task.delay(timeout, function()
        if not requestCompleted then
            warn(`Request for {url} timed out after {timeout} seconds`)
            task.cancel(requestThread)
            result = "Request timed out"
            requestCompleted = true
        end
    end)

    while not requestCompleted do task.wait() end
    if coroutine.status(timeoutThread) ~= "dead" then task.cancel(timeoutThread) end
    if not success then warn(`Failed to process {url}: {result}`) end
    return if success then result else nil
end

local requestsDisabled = true
local InterfaceBuild = '3K3W'
local Release = "Build 1.68"
local RayfieldFolder = "Rayfield"
local ConfigurationFolder = RayfieldFolder.."/Configurations"
local ConfigurationExtension = ".rfld"
local settingsTable = {
    General = {
        rayfieldOpen = {Type='bind', Value='K', Name='Rayfield Keybind'}
    },
    System = {
        usageAnalytics = {Type='toggle', Value=true, Name='Analytics'}
    }
}

local overriddenSettings = {} 
local function overrideSetting(category, name, value)
    overriddenSettings[category.."."..name] = value
end
local function getSetting(category, name)
    local key = category.."."..name
    if overriddenSettings[key] ~= nil then return overriddenSettings[key]
    elseif settingsTable[category][name] ~= nil then return settingsTable[category][name].Value end
end

local HttpService = getService('HttpService')
local RunService = getService('RunService')


task.wait(1)

local function loadPrompt()
    local useStudio = RunService:IsStudio() or false
    local prompt = useStudio and require(script.Parent.prompt) or loadWithTimeout('https://raw.githubusercontent.com/SiriusSoftwareLtd/Sirius/refs/heads/request/prompt.lua')
    if not prompt and not useStudio then
        warn("Failed to load prompt library, fallback used")
        prompt = { create=function() end }
    end
    return prompt
end

local prompt = loadPrompt()


local function loadSettings()
    local file = nil
    local success, result = pcall(function()
        if isfolder and isfolder(RayfieldFolder) then
            if isfile and isfile(RayfieldFolder..'/settings'..ConfigurationExtension) then
                file = readfile(RayfieldFolder..'/settings'..ConfigurationExtension)
            end
        end
        if useStudio then
            file = [[{"General":{"rayfieldOpen":{"Value":"K","Type":"bind","Name":"Rayfield Keybind"}}}]]
        end
        if file then
            local success2, decoded = pcall(function() return HttpService:JSONDecode(file) end)
            if success2 then file = decoded else file = {} end
        else
            file = {}
        end
        if not settingsCreated then 
            cachedSettings = file
            return
        end
        if file ~= {} then
            for cat, catData in pairs(settingsTable) do
                if file[cat] then
                    for key, setting in pairs(catData) do
                        if file[cat][key] then
                            setting.Value = file[cat][key].Value
                        end
                    end
                end
            end
        end
        settingsInitialized = true
    end)
    if not success then warn('Error loading config: '..tostring(result)) end
end
loadSettings()

local function sendAnalytics(eventName, scriptName)
    if not requestsDisabled then
        local analyticsLib = loadWithTimeout("https://analytics.sirius.menu/script")
        if analyticsLib and type(analyticsLib.load) == "function" then
            analyticsLib:load()
            analyticsLib:report({name=eventName, script={name=scriptName, version=Release}}, {version=InterfaceBuild})
        end
    end
end
sendAnalytics("execution", "Marc Jay Austria UI")

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local RayfieldWindow = Rayfield:CreateWindow({
    Name = "Marc Jay Austria",
    LoadingTitle = "Welcome!",
    LoadingSubtitle = "UI Loading...",
    ConfigurationSaving = { Enabled=false }
})
-- Auto-open UI
task.spawn(function()
    Rayfield:Open()
end)


local Tabs = RayfieldWindow:CreateTab("Universal")
local toggles = { AutoStart=false, Easy=false, Normal=false, Hard=false, Insane=false, Impossible=false }


Tabs:CreateToggle({
    Name = "Auto-Start",
    CurrentValue = false,
    Callback = function(v) toggles.AutoStart = v end
})


task.spawn(function()
    while true do
        task.wait(1)
        if toggles.AutoStart then
            pcall(function()
                game:GetService("ReplicatedStorage"):WaitForChild("RemoteFunctions"):WaitForChild("RestartGame"):InvokeServer()
            end)
        end
    end
end)


for diffName, diffVal in pairs({Easy="dif_easy", Normal="dif_normal", Hard="dif_hard", Insane="dif_insane", Impossible="dif_impossible"}) do
    task.spawn(function()
        while true do
            task.wait(1)
            if toggles[diffName] then
                pcall(function()
                    game:GetService("ReplicatedStorage"):WaitForChild("RemoteFunctions"):WaitForChild("PlaceDifficultyVote"):InvokeServer(diffVal)
                end)
            end
        end
    end)
end


