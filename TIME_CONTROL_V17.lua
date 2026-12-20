-- KORPS TIME CONTROL V1.7
-- Set /gamerule doDaylightCycle false manually.
if not commands then error("Command Computer necessario",0) end
local function run(cmd)
    local ok, output, value = commands.exec(cmd)
    if not ok then error(textutils.serialize(output),0) end
    return value
end
local daytime = run("time query daytime")
local last = os.clock()
local budget = 0
local added = 0
term.clear()
while true do
    sleep(0.25)
    local now = os.clock()
    budget = budget + now - last
    last = now
    local delta = 0
    local pos = daytime
    while true do
        local cost = pos < 12000 and 1500/12000 or 1200/12000
        if budget < cost then break end
        budget = budget - cost
        delta = delta + 1
        pos = (pos + 1) % 24000
    end
    if delta > 0 then
        daytime = run("time add "..delta)
        added = added + delta
    end
    term.setCursorPos(1,1)
    local lines = {"KORPS TIME CONTROL V1.7","DIA: 25 MIN | NOITE: 20 MIN","CICLO: 45 MINUTOS","FASE: "..(daytime < 12000 and "DIA" or "NOITE"),"HORARIO: "..daytime,"TICKS ADICIONADOS: "..added,"STATUS: ATIVO"}
    for _,line in ipairs(lines) do term.clearLine(); print(line) end
end
