-- KORPS TIME CONTROL V1.2
-- Run /gamerule doDaylightCycle false manually before starting.
local minutos = 40
if not commands then error("Use um Command Computer!", 0) end
term.clear()
term.setCursorPos(1, 1)
print("KORPS - TIME CONTROL V1.2")
print("CICLO: 40 MINUTOS")
print("STATUS: ATIVO")
while true do
    sleep(minutos / 400)
    local called, ok, output = pcall(commands.exec, "time add 1")
    if not called or not ok then
        print("ERRO NO AVANCO TEMPORAL")
        local detail = called and output or ok
        if type(detail) == "table" then
            for k,v in pairs(detail) do print(tostring(k)..": "..tostring(v)) end
        else
            print(tostring(detail))
        end
        sleep(1)
    end
end
