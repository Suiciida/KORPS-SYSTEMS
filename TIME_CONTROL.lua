-- KORPS TIME CONTROL V1.1
local minutos = 40
if not commands then error("Use um Command Computer!") end
local function run(cmd)
    local ok, lines, result = commands.exec(cmd)
    return ok, table.concat(lines or {}, "\n"), result
end
local ok, msg = run("gamerule doDaylightCycle false")
local checked, info, value = run("gamerule doDaylightCycle")
if not checked or value ~= 0 then
    error("Gamerule: " .. msg .. "\n" .. info, 0)
end
term.clear()
term.setCursorPos(1,1)
print("KORPS - TIME CONTROL V1.1")
print("STATUS: ATIVO")
print("CICLO: " .. minutos .. " MINUTOS")
while true do
    sleep(minutos / 400)
    local success, output = run("time add 1")
    if not success then
        print("ERRO: " .. output)
        sleep(1)
    end
end
