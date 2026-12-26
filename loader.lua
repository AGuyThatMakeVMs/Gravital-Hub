-- Gravital Hub | Stable Loader
local URL = "https://raw.githubusercontent.com/AGuyThatMakeVMs/Gravital-Hub/main/GravitalHub.lua"

local ok, source = pcall(function()
    return game:HttpGet(URL)
end)

if not ok or type(source) ~= "string" or #source == 0 then
    warn("[Gravital Hub] Não foi possível baixar a versão mais recente.")
    return
end

local compile, compileError = loadstring(source)
if not compile then
    warn("[Gravital Hub] Erro ao compilar: " .. tostring(compileError))
    return
end

local ran, runtimeError = pcall(compile)
if not ran then
    warn("[Gravital Hub] Erro ao executar: " .. tostring(runtimeError))
end
