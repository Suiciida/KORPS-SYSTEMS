-- KORPS ADM server 1.0
if not commands then error("Command Computer necessario") end
local protocol="korps.adm.v1"
local function prompt(s) write(s); return read() end
local cfg
if fs.exists("adm.cfg") then local f=fs.open("adm.cfg","r"); cfg=textutils.unserialize(f.readAll()); f.close() end
if not cfg then
 local id=tonumber(prompt("ID do Pocket: "))
 if not id then error("ID invalido") end
 cfg={id=id}; local f=fs.open("adm.cfg","w"); f.write(textutils.serialize(cfg)); f.close()
end
local modem=peripheral.find("modem",function(n,m) return m.isWireless() end)
if not modem then error("Modem wireless necessario") end
rednet.open(peripheral.getName(modem))
print("KORPS ADM / CENTRAL "..os.getComputerID())
print("Pocket autorizado: "..cfg.id)
print("Modo seguro: aprovacao LOCAL de cada comando.")
while true do
 local id,m=rednet.receive(protocol)
 if id==cfg.id and type(m)=="table" and type(m.command)=="string" and type(m.nonce)=="number" and #m.command<=16000 and not m.command:find("[%c]") then
  local cmd=m.command:gsub("^/","")
  print("\nSolicitacao de "..id..":")
  print(cmd)
  write("Executar? [s/N] ")
  local yes=read()
  local ok,out=false,{"Negado pela central"}
  if yes:lower()=="s" then
   local safe,a,b=pcall(commands.exec,cmd)
   ok=safe and a or false
   out=safe and b or {tostring(a)}
  end
  rednet.send(id,{nonce=m.nonce,ok=ok,output=out},protocol)
 end
end
