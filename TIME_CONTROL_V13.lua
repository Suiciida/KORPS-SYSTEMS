print("KORPS TIME CONTROL V1.4")
print("CICLO: 25 MINUTOS")
if not commands then
    print("ERRO: Command Computer necessario")
    return
end
local step = 0
while true do
    step = step % 4 + 1
    local ok, output = commands.exec("time add 1")
    if not ok then
        print(textutils.serialize(output))
        return
    end
    sleep(step == 4 and 0.1 or 0.05)
end
