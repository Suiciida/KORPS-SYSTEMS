-- KORPS ADM Pocket 1.0 | Minecraft 1.20.1
local protocol="korps.adm.v1"
local modem=peripheral.find("modem",function(n,m) return m.isWireless() end)
if not modem then error("Modem wireless necessario") end
rednet.open(peripheral.getName(modem))
local function ask(s,d) print(s); return read(nil,nil,nil,d or "") end
local central=tonumber(settings.get("korps.adm.central") or ask("ID da central:"))
if not central then error("ID invalido") end
settings.set("korps.adm.central",central); settings.save()
local function header(s)
 term.setBackgroundColor(colors.black); term.clear(); term.setCursorPos(1,1)
 term.setTextColor(colors.red); print("KORPS // ADM"); term.setTextColor(colors.white); print(s)
end
local function menu(title,a)
 local i,top=1,1
 while true do
  header(title); local w,h=term.getSize(); local cap=math.max(1,h-4)
  if i<top then top=i elseif i>=top+cap then top=i-cap+1 end
  for j=top,math.min(#a,top+cap-1) do
   term.setCursorPos(1,j-top+3); term.setBackgroundColor(j==i and colors.gray or colors.black); term.clearLine(); term.write(((j==i and "> " or "  ")..a[j]):sub(1,w))
  end
  term.setBackgroundColor(colors.black); term.setCursorPos(1,h); term.write("W/S ENTER Q")
  local e,k,x,y=os.pullEvent()
  if e=="key" then
   if k==keys.w or k==keys.up then i=math.max(1,i-1)
   elseif k==keys.s or k==keys.down then i=math.min(#a,i+1)
   elseif k==keys.enter then return i
   elseif k==keys.q or k==keys.escape then return nil end
  elseif e=="mouse_scroll" then i=math.max(1,math.min(#a,i+k))
  elseif e=="mouse_click" and y>=3 and y<3+cap and a[top+y-3] then return top+y-3 end
 end
end
local history={}
local function send(cmd)
 header("REVISAR"); print(cmd)
 if ask("Enviar? [s/N]"):lower()~="s" then return end
 local nonce=os.epoch("utc")
 rednet.send(central,{command=cmd,nonce=nonce},protocol)
 print("Aguardando aprovacao local...")
 local deadline=os.epoch("utc")+120000
 while os.epoch("utc")<deadline do
  local id,r=rednet.receive(protocol,math.max(0,(deadline-os.epoch("utc"))/1000))
  if not id then break end
  if id==central and type(r)=="table" and r.nonce==nonce then
   term.setTextColor(r.ok and colors.lime or colors.red); print(r.ok and "OK" or "FALHA"); term.setTextColor(colors.white)
   for _,v in ipairs(type(r.output)=="table" and r.output or {}) do print(tostring(v)) end
   history[#history+1]=cmd; ask("ENTER para voltar"); return
  end
 end
 print("Sem resposta. Verifique a central."); ask("ENTER")
end
local function json(v) return textutils.serializeJSON(v) end
local function snbt(s) return '"'..s:gsub('\\','\\\\'):gsub('"','\\"')..'"' end
local function target() local t=ask("Nick ou seletor:","KORPS23"); if t:match("^[%w_]+$") or t=="@a" or t=="@p" or t=="@r" then return t end end
local function item()
 local d={id="minecraft:diamond_sword",count="1",name="",color="white",lore={},ench={},unbreak=false,glow=false,model="",extra=""}
 while true do
  local k=menu("EDITOR NBT",{"Item: "..d.id,"Quantidade: "..d.count,"Nome: "..d.name,"Cor: "..d.color,"Lore ("..#d.lore..")","Encantos ("..#d.ench..")","Inquebravel: "..tostring(d.unbreak),"Brilho: "..tostring(d.glow),"CustomModelData: "..d.model,"NBT extra","REVISAR / GIVE"})
  if not k then return end
  header("EDITOR NBT")
  if k==1 then d.id=ask("ID do item:",d.id)
  elseif k==2 then d.count=ask("Quantidade:",d.count)
  elseif k==3 then d.name=ask("Nome:",d.name)
  elseif k==4 then local a={"white","black","dark_blue","dark_green","dark_aqua","dark_red","dark_purple","gold","gray","dark_gray","blue","green","aqua","red","light_purple","yellow"}; local i=menu("COR",a); if i then d.color=a[i] end
  elseif k==5 then local s=ask("Linha Lore (vazio limpa):"); if s=="" then d.lore={} else d.lore[#d.lore+1]=s end
  elseif k==6 then local e=ask("ID encanto (vazio limpa):"); if e=="" then d.ench={} else local l=tonumber(ask("Nivel:","1")); if e:match("^[a-z0-9_.:/-]+$") and l and l%1==0 and l>=1 and l<=32767 then d.ench[#d.ench+1]="{id:"..snbt(e)..",lvl:"..l.."s}" end end
  elseif k==7 then d.unbreak=not d.unbreak
  elseif k==8 then d.glow=not d.glow
  elseif k==9 then d.model=ask("Numero (vazio remove):",d.model)
  elseif k==10 then d.extra=ask("Campos SNBT sem chaves externas:",d.extra)
  elseif k==11 then
   local count=tonumber(d.count); local model=tonumber(d.model)
   if not d.id:match("^[a-z0-9_.:/-]+$") or not count or count%1~=0 or count<1 or count>6400 or (d.model~="" and (not model or model%1~=0 or model<0 or model>2147483647)) then print("Campos invalidos"); ask("ENTER")
   else
    local tags,display={},{}
    if d.name~="" then display[#display+1]="Name:"..snbt(json({text=d.name,color=d.color,italic=false})) end
    if #d.lore>0 then local l={}; for _,v in ipairs(d.lore) do l[#l+1]=snbt(json({text=v,italic=false})) end; display[#display+1]="Lore:["..table.concat(l,",").."]" end
    if #display>0 then tags[#tags+1]="display:{"..table.concat(display,",").."}" end
    if d.unbreak then tags[#tags+1]="Unbreakable:1b" end
    if #d.ench>0 then tags[#tags+1]="Enchantments:["..table.concat(d.ench,",").."]" elseif d.glow then tags[#tags+1]="Enchantments:[{}]" end
    if model then tags[#tags+1]="CustomModelData:"..model end
    if d.extra~="" then tags[#tags+1]=d.extra end
    local t=target(); if t then send("give "..t.." "..d.id..(#tags>0 and "{"..table.concat(tags,",").."}" or "").." "..count) end
   end
  end
 end
end
while true do
 local k=menu("CENTRAL "..central,{"Console livre","Gamemode","Teleportar","Tempo / clima","Criar item NBT","Fakename","Jogadores online","Historico","Sair"})
 if not k or k==9 then break end
 header("ADMINISTRACAO")
 if k==1 then local c=ask("Comando:"); if c~="" then send(c) end
 elseif k==2 then local a={"survival","creative","adventure","spectator"}; local i=menu("GAMEMODE",a); if i then local t=target(); if t then send("gamemode "..a[i].." "..t) end end
 elseif k==3 then local t=target(); if t then send("tp "..t.." "..ask("Destino / XYZ:")) end
 elseif k==4 then local a={"time set day","time set night","weather clear","weather rain","weather thunder"}; local i=menu("MUNDO",a); if i then send(a[i]) end
 elseif k==5 then item()
 elseif k==6 then local t=target(); if t then local n=ask("Nome com cores & (vazio limpa):"); send(n=="" and "fakename clear "..t or "fakename set "..t.." "..snbt(n)) end
 elseif k==7 then send("list")
 elseif k==8 and #history>0 then local i=menu("HISTORICO",history); if i then send(history[i]) end end
end
header("SESSAO ENCERRADA")
