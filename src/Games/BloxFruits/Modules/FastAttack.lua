local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Character = require(script.Parent.Character)

local FastAttack = {
    Enabled = false,
    Delay = 0.4,
    Range = 60,
    RemoveAnimation = false,
}

local DEFAULT_HITBOX = 55
local DEFAULT_INCREMENT = 4

local virtualUser = nil
pcall(function()
    virtualUser = game:GetService("VirtualUser")
end)

local connection = nil
local frameworkCache = nil
local frameworkMissingSince = nil
local lastDiscovery = -1
local lastAttack = 0

-- Helpers for executor / Luau upvalue APIs

local function getUpvalues(fn)
    if type(fn) ~= "function" then
        return nil
    end

    local getter = (debug and debug.getupvalues) or getupvalues
    if type(getter) == "function" then
        local ok, values = pcall(getter, fn)
        if ok and type(values) == "table" then
            return values
        end
    end

    local getUpvalue = debug and debug.getupvalue
    if type(getUpvalue) == "function" then
        local values = {}
        for index = 1, 256 do
            local ok, name, value = pcall(getUpvalue, fn, index)
            if not ok or name == nil then
                break
            end
            values[index] = value
        end
        if next(values) ~= nil then
            return values
        end
    end

    return nil
end

local function isControllerLike(value)
    if type(value) ~= "table" then
        return false
    end
    local okAttack, attack = pcall(function()
        return value.attack
    end)
    if okAttack and type(attack) == "function" then
        return true
    end
    local okEquipped, equipped = pcall(function()
        return value.equipped
    end)
    if okEquipped and type(equipped) == "boolean" then
        return true
    end
    local okCooldown, cooldown = pcall(function()
        return value.timeToNextAttack
    end)
    return okCooldown and type(cooldown) == "number"
end

local function inspectTable(value)
    if type(value) ~= "table" then
        return nil, nil
    end
    if isControllerLike(value) then
        return nil, value
    end
    local ok, activeController = pcall(function()
        return value.activeController
    end)
    if ok and isControllerLike(activeController) then
        return value, activeController
    end
    local okGet, getter = pcall(function()
        return value.getActiveController
    end)
    if okGet and type(getter) == "function" then
        local okCall, controller = pcall(getter, value)
        if okCall and isControllerLike(controller) then
            return value, controller
        end
    end
    return nil, nil
end

local function looksLikeFramework(value)
    if type(value) ~= "table" then
        return false
    end
    local keys = {
        "activeController",
        "controllers",
        "currentController",
        "getController",
        "getActiveController",
        "createController",
    }
    for _, key in ipairs(keys) do
        local ok, field = pcall(rawget, value, key)
        if ok and field ~= nil then
            return true
        end
    end
    return false
end

local function analyzeUpvalues(upvalues)
    if type(upvalues) ~= "table" then
        return nil, nil
    end

    for _, value in pairs(upvalues) do
        local frameworkTable, controller = inspectTable(value)
        if frameworkTable then
            return frameworkTable, controller
        end
        if controller then
            return nil, controller
        end
    end

    -- CombatFramework stores its controller table in upvalue #2.
    local second = upvalues[2] or upvalues["2"]
    if type(second) == "table" then
        return second, nil
    end

    for _, value in pairs(upvalues) do
        if looksLikeFramework(value) then
            return value, nil
        end
    end

    return nil, nil
end

local function analyzeModuleResult(result)
    if type(result) == "function" then
        local upvalues = getUpvalues(result)
        if upvalues then
            return analyzeUpvalues(upvalues)
        end
        return nil, nil
    end
    if type(result) == "table" then
        local frameworkTable, controller = inspectTable(result)
        if frameworkTable or controller then
            return frameworkTable, controller
        end
        for _, value in pairs(result) do
            local nestedFramework, nestedController = inspectTable(value)
            if nestedFramework then
                return nestedFramework, nestedController
            end
            if nestedController then
                return nil, nestedController
            end
        end
        if looksLikeFramework(result) then
            return result, nil
        end
    end
    return nil, nil
end

local function scanRegistry(moduleScript)
    if type(getreg) ~= "function" or type(getfenv) ~= "function" then
        return nil, nil
    end
    local okRegistry, registry = pcall(getreg)
    if not okRegistry or type(registry) ~= "table" then
        return nil, nil
    end

    local scanned = 0
    for _, value in pairs(registry) do
        if type(value) == "function" and scanned < 8000 then
            scanned += 1
            local okEnv, env = pcall(getfenv, value)
            if okEnv and type(env) == "table" and env.script == moduleScript then
                local upvalues = getUpvalues(value)
                if upvalues then
                    local frameworkTable, controller = analyzeUpvalues(upvalues)
                    if frameworkTable or controller then
                        return frameworkTable, controller
                    end
                end
            end
        end
    end
    return nil, nil
end

local function discoverFramework()
    local playerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
    local moduleScript = playerScripts and playerScripts:FindFirstChild("CombatFramework")
    if not moduleScript then
        return nil, nil
    end

    local okRequire, result = pcall(require, moduleScript)
    if okRequire then
        local frameworkTable, controller = analyzeModuleResult(result)
        if frameworkTable or controller then
            return frameworkTable, controller
        end
    end

    return scanRegistry(moduleScript)
end

local function readActiveController(frameworkTable)
    if type(frameworkTable) ~= "table" then
        return nil
    end
    local ok, controller = pcall(function()
        return frameworkTable.activeController
    end)
    if ok and isControllerLike(controller) then
        return controller
    end
    local getter = rawget(frameworkTable, "getActiveController") or rawget(frameworkTable, "getController")
    if type(getter) == "function" then
        local okCall, result = pcall(getter, frameworkTable)
        if okCall and isControllerLike(result) then
            return result
        end
    end
    return nil
end

local function getActiveController()
    if frameworkCache then
        local controller = readActiveController(frameworkCache)
        if controller then
            frameworkMissingSince = nil
            return controller
        end
        local now = os.clock()
        if not frameworkMissingSince then
            frameworkMissingSince = now
        elseif now - frameworkMissingSince > 2 then
            frameworkCache = nil
            frameworkMissingSince = nil
        end
    end

    local now = os.clock()
    if now - lastDiscovery >= 0.5 then
        lastDiscovery = now
        local frameworkTable, controller = discoverFramework()
        if frameworkTable then
            frameworkCache = frameworkTable
            frameworkMissingSince = nil
        end
        if controller then
            return controller
        end
        if frameworkTable then
            controller = readActiveController(frameworkTable)
            if controller then
                return controller
            end
        end
    end

    return nil
end

-- Attack logic

local function setField(controller, key, value)
    pcall(function()
        controller[key] = value
    end)
end

local function resetController(controller)
    setField(controller, "timeToNextAttack", 0)
    setField(controller, "timeToNextBlock", 0)
    setField(controller, "attacking", false)
    setField(controller, "blocking", false)
    setField(controller, "focusStart", 0)
    setField(controller, "currentAttackTrack", 0)
    setField(controller, "increment", DEFAULT_INCREMENT)
    setField(controller, "hitboxMagnitude", tonumber(FastAttack.Range) or 60)

    local humanoid = rawget(controller, "humanoid")
    if humanoid then
        pcall(function()
            humanoid.AutoRotate = true
        end)
    end
end

local function clearBasicAnimations(controller)
    pcall(function()
        local animator = rawget(controller, "animator")
        local anims = animator and animator.anims
        local basic = anims and anims.basic
        if type(basic) ~= "table" then
            return
        end
        for _, track in pairs(basic) do
            pcall(function()
                track:Stop(0)
            end)
        end
    end)
end

local function isEquipped(controller)
    local ok, equipped = pcall(function()
        return controller.equipped
    end)
    if not ok then
        return false
    end
    return equipped ~= false
end

local function callControllerAttack(controller)
    local okGet, attack = pcall(function()
        return controller.attack
    end)
    if not okGet or type(attack) ~= "function" then
        return false
    end
    local ok = pcall(attack, controller)
    return ok
end

local function clickAttack()
    if not virtualUser then
        return false
    end
    local ok = pcall(function()
        virtualUser:CaptureController()
        virtualUser:ClickButton1(Vector2.new(0, 0))
    end)
    return ok
end

local function onRenderStepped()
    if not FastAttack.Enabled then
        return
    end
    if not Character.IsAlive() then
        return
    end

    local controller = getActiveController()
    if not controller then
        return
    end

    resetController(controller)

    if FastAttack.RemoveAnimation then
        clearBasicAnimations(controller)
    end

    local now = os.clock()
    local delay = math.max(tonumber(FastAttack.Delay) or 0.4, 0.01)
    if now - lastAttack < delay then
        return
    end
    if not isEquipped(controller) then
        return
    end

    if callControllerAttack(controller) then
        lastAttack = now
        if FastAttack.RemoveAnimation then
            clearBasicAnimations(controller)
        end
    elseif clickAttack() then
        lastAttack = now
    end
end

local function restoreControllerRange()
    if frameworkCache then
        local controller = readActiveController(frameworkCache)
        if controller then
            setField(controller, "hitboxMagnitude", DEFAULT_HITBOX)
        end
    end
end

function FastAttack.SetEnabled(enabled)
    enabled = enabled == true
    local wasEnabled = FastAttack.Enabled
    FastAttack.Enabled = enabled

    if enabled then
        lastAttack = 0
        lastDiscovery = -1
        frameworkMissingSince = nil
        if not connection then
            connection = RunService.RenderStepped:Connect(onRenderStepped)
        end
        onRenderStepped()
    else
        if connection then
            connection:Disconnect()
            connection = nil
        end
        if wasEnabled then
            restoreControllerRange()
        end
    end
end

function FastAttack.SetDelay(value)
    FastAttack.Delay = math.clamp(tonumber(value) or FastAttack.Delay, 0.01, 5)
end

function FastAttack.SetRange(value)
    FastAttack.Range = math.clamp(tonumber(value) or FastAttack.Range, 10, 300)
    if FastAttack.Enabled then
        local controller = getActiveController()
        if controller then
            setField(controller, "hitboxMagnitude", FastAttack.Range)
        end
    end
end

function FastAttack.SetRemoveAnimation(enabled)
    FastAttack.RemoveAnimation = enabled == true
end

return FastAttack
