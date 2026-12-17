local fs = require("@lune/fs")
local process = require("@lune/process")
local BuildCodegen = require("modules/BuildCodegen")

fs.writeDir("dist")

local result = process.spawn("rojo", {"build", "default.project.json", "-o", "dist/main.rbxm"})
if result.code ~= 0 then
    error("rojo build failed:\n" .. (result.stderr or ""))
end

local Module = fs.readFile("dist/main.rbxm")
local ModelCodegen = BuildCodegen(Module, false)
local Header = fs.readFile("build/header.luau")

fs.writeFile("dist/main.lua", Header .. "\n" .. ModelCodegen)
print("Build complete: dist/main.lua")
