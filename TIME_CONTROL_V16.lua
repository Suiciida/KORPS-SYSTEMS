-- KORPS TIME CONTROL V1.6
-- Disable doDaylightCycle manually in Minecraft.
print("KORPS TIME CONTROL V1.6")
if not commands then error("Command Computer necessario",0) end
local start = os.clock()
local added = 0
while true do
    sleep(0.25)
    local target = math.floor((os.clock()-start)*(40/3))
    local delta = target-added
    if delta > 0 then
        local ok, output, daytime = commands.exec("time add "..delta)
        if not ok then
            print(textutils.serialize(output))
            return
        end
        added = added + delta
        term.setCursorPos(1,2)
        term.clearLine()
        print("CICLO: 30 MINUTOS")
        term.clearLine()
        print("HORARIO: "..tostring(daytime))
        term.clearLine()
        print("TICKS ADICIONADOS: "..added)
        term.clearLine()
        print("STATUS: ATIVO")
    end
end
