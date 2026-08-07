if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

while not Players.LocalPlayer do task.wait() end
local LocalPlayer = Players.LocalPlayer

local XRAY_TRANSPARENCY = 0.8
local xraySpoofed       = {}
local xrayEnabled       = false
local xrayDescConn      = nil
local xrayHookInstalled = false

local function shouldXray(obj)
    if not obj:IsA("BasePart") then return false end
    local n = obj.Name:lower()
    local p = obj.Parent and obj.Parent.Name:lower() or ""
    return n:find("base") or n:find("claim") or p:find("base") or p:find("claim")
end

local function installXrayHook()
    if xrayHookInstalled then return end
    if not (hookmetamethod and checkcaller) then return end
    
    xrayHookInstalled = true
    local oldIndex
    oldIndex = hookmetamethod(game, "__index", function(self, key)
        if not checkcaller()
            and typeof(self) == "Instance"
            and self:IsA("BasePart")
            and key == "LocalTransparencyModifier"
            and xraySpoofed[self] ~= nil then
            return xraySpoofed[self]
        end
        return oldIndex(self, key)
    end)
end

local function applyXray(obj)
    if not xrayEnabled then return end
    if not shouldXray(obj) then return end
    
    xraySpoofed[obj] = 0
    obj.LocalTransparencyModifier = XRAY_TRANSPARENCY
end

local function enableXray()
    xrayEnabled = true
    installXrayHook()
    
    if xrayDescConn then 
        xrayDescConn:Disconnect()
        xrayDescConn = nil 
    end
    
    for _, obj in ipairs(Workspace:GetDescendants()) do
        applyXray(obj)
    end
    
    xrayDescConn = Workspace.DescendantAdded:Connect(function(obj)
        task.wait()
        applyXray(obj)
    end)
    
    pcall(function()
        LocalPlayer.DevEnableMouseLock = true
        LocalPlayer.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if xrayEnabled then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            applyXray(obj)
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if not xrayEnabled then return end
    local cam = Workspace.CurrentCamera
    if cam and cam.CameraSubject and cam.CameraType == Enum.CameraType.Custom then
        cam.CFrame = cam.CFrame
    end
end)

enableXray()
