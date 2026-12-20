print("KORPS TIME CONTROL V1.3")
print("CICLO: 40 MINUTOS")
if not commands then
    print("ERRO: Command Computer necessario")
    return
end
while true do
    local ok, output = commands.exec("time add 1")
    if not ok then
        print(textutils.serialize(output))
        return
    end
    sleep(0.1)
end
