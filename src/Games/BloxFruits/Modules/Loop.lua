local Loop = {}
Loop.__index = Loop

function Loop.new(callback, interval)
    local self = setmetatable({
        Callback = callback,
        Interval = interval or 0.1,
        Running = false,
        Token = nil,
        LastError = nil,
    }, Loop)
    return self
end

function Loop:Start()
    if self.Running then
        return self
    end

    self.Running = true
    local token = {}
    self.Token = token

    task.spawn(function()
        while self.Running and self.Token == token do
            local ok, err = pcall(self.Callback)
            if not ok then
                if self.LastError ~= err then
                    self.LastError = err
                    warn("[Define Hub] Loop error: " .. tostring(err))
                end
            else
                self.LastError = nil
            end

            if self.Running and self.Token == token then
                task.wait(self.Interval)
            end
        end
    end)

    return self
end

function Loop:Stop()
    self.Running = false
    self.Token = nil
    return self
end

function Loop:IsRunning()
    return self.Running
end

return Loop
