-- KORPS SYSTEMS - TIME CONTROL
-- Minecraft 1.20.1 / CC:Tweaked Command Computer
local minutos = 40
local intervalo = minutos / 400
if not commands then error("Use um Command Computer!") end
assert(commands.exec("gamerule doDaylightCycle false"))
term.clear()
term.setCursorPos(1, 1)
print("KORPS - TIME CONTROL")
print("STATUS: ATIVO")
print("CICLO: " .. minutos .. " MINUTOS")
while true do
    sleep(intervalo)
    assert(commands.exec("time add 1"))
end
