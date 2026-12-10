local g=assert(peripheral.wrap("left"),"GPU ausente")
local m=assert(peripheral.wrap("back"),"Monitor ausente")
local cats={
 {name="EXPLORADORES",rgb={190,255,0},color=colors.lime,metric="Atendimento clinico",icon="iVBORw0KGgoAAAANSUhEUgAAABcAAAAgCAYAAAD5VeO1AAAAiklEQVR42tWVQRLAIAgDG8b/P6lfS6891KlgUq1XNSyBAZw8bCeS7+kUt5EzS78NuU2clcJuawsV4vxlQTlznyWHyxZkA4SgkJwlR8WeJd3CJCWV5JLZArUtfFkUHM0mEtR0zZaSPa1Dh8EAT0sEy/ocqnYMxVLoBQ0X9WeeU0zNuzgc5K3wZxjkAtcyH/SisWr/AAAAAElFTkSuQmCC"},
 {name="COMBATENTES",rgb={255,45,45},color=colors.red,metric="Atendimento clinico",icon="iVBORw0KGgoAAAANSUhEUgAAACAAAAAYCAYAAACbU/80AAAAlklEQVR42s1WQQrAIAwzpf//cncaDOmwalPdUTCJNjGDtbOf/qyzdKFfkEJyF1sKyV0O2Jgc2af+4r4CjEAcEQIhnTqMKYdT6AoAke/+GF4xAtYtuJiRd2AmJdMYsmg+yyD3RoCCsWPUhiD5ADN17G2wDMJrY2hFVdx6Po00FqmOhx7YfZRC+zTRWFgRrRlO3kkQTv+WP0ZCIjCQZFRDAAAAAElFTkSuQmCC"},
 {name="MAQUINARIOS",rgb={225,255,0},color=colors.yellow,metric="Atendimento clinico",icon="iVBORw0KGgoAAAANSUhEUgAAACAAAAAcCAYAAAAAwr0iAAAAh0lEQVR42u1WMRKAIAwjPf7/R18SF1erFdKiZxa2NoQ0BRtbKawVox+npwM+rYBl3PIVCvwEPDCLACpzQI0zFdGTGkkVYMYUUGVQG8j9u83h1VWZEGoPcNbmtMrmUQKSP4MFi02PZcs0nIIAVlCgbBnhwh8YIYAJrqfqCbDaFMg8gIfKhLJiBydKEi8wqb80AAAAAElFTkSuQmCC"},
 {name="MAGIOLOGOS",rgb={170,50,255},color=colors.purple,metric="Atendimento clinico",icon="iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAAvElEQVR42t1XWxKDQAjbMNz/DN40/nY6tRrIdrX87oMYkgWxDY6VEWNxOABwNQDcpQQlJtKciCojWUyKL3uolCgNiV/X6NQARbGxItA0CIpvydhlQPkSfliHIsTbvQOcYMu2DTGTmU4J6OgHzpeQFcbC1dWqwKNQ6yObndkPbg3AYcVo2qwd2TyPLoBwX6iyF66LnBqACcSl6SjclKqjWYhev9J86HTB0ZhFlzOUbsgZlsxfev5v/w2fDWAH5KIn8ilXLTUAAAAASUVORK5CYII="}}
local logo="iVBORw0KGgoAAAANSUhEUgAAAJgAAAAnCAYAAADzXoGBAAACrUlEQVR42u2c0Y7EIAhFxfT/f/nuw2YnmyZTQa5IW0jmZbcFlSOCOiMAWqB8Myat5JFyOKC4ggQT4Mmk/YIzsXQSXN53drxXshkwbHB2QfYSwHY6rCB7eA7mcZSQHI3J3Gr0HpR9mClKYBgPuXjXMoajdshEn70siCUHGyn6/2En3bsjGRbaBGlygdQuZvTHFWCemcOu7GRBlSgJ4IqGbEU/RLtS9IVOEiIIchExGxlAGAZ2dVEjyfScnxtCJv82WrEYmsiCQBzvQKlvxqkwQm3JjYSUNzbDJBrZ/CT50YlgSwazFa7ZtluLoG9L5UwxhS8rgwYiDHR+feZIHLmwwC4m/7d6YoycuEuXxU+iSfKzyZv2tpi5JUsXlJMGp2c/n+MGA78ikmWeSN69RKauM2SwAtmDI8lsJYigCLLaNoIn1IwuYW6d9M1OfiNkK8AQki4htgt/gHmdLJsg2xFZMkFmWQnOuqTN7y2aIOukSBIJ2c6CAsFt9tyTG1V7rMrxUmcnLld3gIyxBMye/yEJZKEVfl9t4KGQWcdmtGMuRFsSPFYmwOQmkCHAhvcZKOE650UeW1pdM5X/lD8YG62rIPMkopGQsW0LsT0R4wVtDuZpVGSFhc2QaSOPKN8fRQ0hQMa6+mTp5+8fL762xjwDa8Eg1zeNkkjf6KRdFRAa71o340YpU4/XFojtUeVgWSBjRUbNRi37GdZZoBeyHWkMutNhEZAxl90Vfanl2BHBsi6XnjZqEt7RMmGxpTkn9E4MkCaX5dhJFRh6opmKiiJphDae2S4c4mZwCak/UUl++Hgd5AEVMjy7AGJ9gbhysBf2Gcns4aFjJNGAZbuSs/pnoZhHUVHHWtovAKkvBLwxgpVERpXAXzisY57KwR6T95RUkl9SgJWU3ASwyqteKj9iFedcZ86k4gAAAABJRU5ErkJggg=="
local db={next=1,patients={},emergency=false}
local path="medical_data"
local function read(p)
 if fs.exists(p) then local f=fs.open(p,"r"); local v=textutils.unserialize(f.readAll()); f.close(); return v end
end
db=read(path) or read(path..".bak") or db
local function save()
 local f=assert(fs.open(path..".tmp","w")); f.write(textutils.serialize(db)); f.close()
 if fs.exists(path..".bak") then fs.delete(path..".bak") end
 if fs.exists(path) then fs.move(path,path..".bak") end
 fs.move(path..".tmp",path)
end
local page,cat,index,patient="home",1,1,nil
local input,field,returnPage,shift="",nil,nil,1
local active,buttons={},{}
local phase=0
local function go(p) page=p end
local function log(s) patient.history=patient.history or {}; table.insert(patient.history,1,s); save() end
local function edit(f,p) field=f; input=patient[f] or ""; returnPage=p; shift=1; go("keyboard") end
local function btn(i,label,fn,col) buttons[i]={label=label,fn=fn,color=col} end
local function list()
 local a={}; for _,p in ipairs(db.patients) do if p.cat==cat then a[#a+1]=p end end; return a
end
local function setup()
 buttons={}
 if page=="home" then
  for i=1,4 do local k=i; btn(10+i,({"EXPLOR.","COMBATE","MAQUIN.","MAGIA"})[i],function() cat=k; index=1; go("division") end,cats[i].color) end
  btn(15,"ALERTA",function() go("emergency") end,colors.red)
 elseif page=="division" then
  btn(11,"INICIO",function() go("home") end); btn(12,"PACIENTES",function() index=1;go("list") end)
  btn(13,"NOVO",function() patient={id=db.next,cat=cat,name="",status="ESTAVEL",history={},admitted=false}; edit("name","new") end)
  btn(14,"ARQUIVO",function() index=1;go("archive") end); btn(15,"ALERTA",function() go("emergency") end,colors.red)
 elseif page=="list" or page=="archive" then
  local a=list(); index=math.max(1,math.min(index,#a))
  btn(11,"VOLTAR",function() go("division") end); btn(12,"ANTERIOR",function() index=math.max(1,index-1) end)
  btn(13,"PROXIMO",function() index=math.min(#a,index+1) end)
  if a[index] then btn(15,"ABRIR",function() patient=a[index]; go(page=="archive" and "history" or "record") end) end
 elseif page=="new" then
  btn(11,"CANCELAR",function() patient=nil;go("division") end)
  btn(13,"NOME",function() edit("name","new") end)
  btn(15,"SALVAR",function() if patient.name~="" then db.next=db.next+1;db.patients[#db.patients+1]=patient;log("Cadastro");go("record") end end)
 elseif page=="record" then
  btn(6,"VITAIS",function() go("vitals") end);btn(10,"HISTORICO",function() index=1;go("history") end)
  btn(11,"VOLTAR",function() go("division") end);btn(12,"DIAGNOST.",function() edit("diagnosis","record") end)
  btn(13,"TRATAR",function() edit("treatment","record") end)
  btn(14,patient.admitted and "ALTA" or "INTERNAR",function() patient.admitted=not patient.admitted;log(patient.admitted and "Internacao" or "Alta") end)
  btn(15,"ESTADO",function() go("status") end)
 elseif page=="status" then
  btn(11,"VOLTAR",function() go("record") end)
  for i,s in ipairs({"ESTAVEL","GRAVE","CRITICO"}) do local v=s;btn(12+i,s,function() patient.status=v;log("Estado: "..v);go("record") end,({colors.green,colors.orange,colors.red})[i]) end
 elseif page=="vitals" then
  btn(11,"VOLTAR",function() go("record") end);btn(15,"ESTADO",function() go("status") end)
 elseif page=="history" then
  btn(11,"VOLTAR",function() go("record") end);btn(12,"ANTERIOR",function() index=math.max(1,index-1) end);btn(15,"PROXIMO",function() index=math.min(math.max(1,#patient.history),index+1) end)
 elseif page=="emergency" then
  btn(11,"INICIO",function() go("home") end);btn(15,db.emergency and "ENCERRAR" or "ATIVAR",function() db.emergency=not db.emergency;save() end,colors.red)
 elseif page=="keyboard" then
  local keys="ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
  for i=1,10 do local ch=keys:sub((shift-1)*10+i,(shift-1)*10+i); if ch~="" then btn(i+5,ch,function() if #input<80 then input=input..ch end end) end end
  btn(1,"CANCELAR",function() go(returnPage) end);btn(2,"PAG "..shift,function() shift=shift%4+1 end)
  btn(3,"ESPACO",function() if #input<80 then input=input.." " end end);btn(4,"APAGAR",function() input=input:sub(1,-2) end)
  btn(5,"OK",function() patient[field]=input;if returnPage~="new" then log(field..": "..input) end;go(returnPage) end)
 end
end
local function remove(k) if active[k] then g.removeDisplay(active[k].id);active[k]=nil end end
for _,id in ipairs(g.listDisplays()) do local i=g.getDisplayInfo(id);if i.x==137 and i.y>=42 and i.y+i.height<=45 and i.z>=559 and i.z+i.width<=564 and i.facing=="east" then g.removeDisplay(id) end end
m.setTextScale(0.5)
m.setPaletteColor(colors.black,0x080e13)
m.setPaletteColor(colors.gray,0x14232d)
local function native()
 local w,h=m.getSize();m.setBackgroundColor(colors.black);m.clear()
 for i,b in pairs(buttons) do
  local c=(i-1)%5;local r=math.floor((i-1)/5)
  local x1=math.floor(c*w/5)+1;local x2=math.floor((c+1)*w/5);local y1=math.floor(r*h/3)+1;local y2=math.floor((r+1)*h/3)
  m.setBackgroundColor(colors.gray);m.setTextColor(b.color or colors.white)
  for y=y1+1,y2-1 do m.setCursorPos(x1+1,y);m.write(string.rep(" ",math.max(0,x2-x1-1))) end
  local s=b.label:sub(1,x2-x1+1);m.setCursorPos(x1+math.floor((x2-x1+1-#s)/2),math.floor((y1+y2)/2));m.write(s)
 end
 if page=="keyboard" then m.setBackgroundColor(colors.black);m.setTextColor(colors.white);m.setCursorPos(1,math.floor(h/3));m.write(input:sub(-w)) end
end
local function surfaces()
 local wanted={}
 for r=0,2 do local c=0;while c<5 do
  if buttons[r*5+c+1] then c=c+1 else local s=c;repeat c=c+1 until c==5 or buttons[r*5+c+1];wanted[r..":"..s..":"..(c-s)]={row=r,col=s,w=c-s} end
 end end
 local old={};for k in pairs(active) do if not wanted[k] then old[#old+1]=k end end;for _,k in ipairs(old) do remove(k) end
 native()
 for k,v in pairs(wanted) do if not active[k] then local id=g.createDisplayAt(137,44-v.row,559+v.col,"east",v.w,1);assert(type(id)=="number","Display indisponivel");v.id=id;active[k]=v end end
end
local function paint()
 local accent=page=="home" and {75,210,230} or cats[cat].rgb
 if db.emergency then accent={255,math.floor(65+25*math.sin(phase/12)),65} end
 for _,v in pairs(active) do
  local id=v.id;local info=g.getDisplayInfo(id);local W,H=info.pixelWidth,info.pixelHeight
  local function rect(x,y,w,h,c) if w>0 and h>0 then g.fillRect(id,math.floor(x),math.floor(y),math.floor(w),math.floor(h),table.unpack(c)) end end
  local function txt(s,x,y,size,c) g.drawText(id,tostring(s),math.floor(x),math.floor(y),table.unpack({c[1],c[2],c[3],"DejaVu Sans",math.max(8,math.floor(size)),"plain"})) end
  local white={230,242,247};local muted={130,160,175}
  g.clear(id,8,14,19);rect(3,3,W-6,H-6,{14,27,36});rect(3,3,W-6,1,accent);rect(3,H-4,W-6,1,{38,65,78})
  local size=math.max(10,math.min(H*.20,W/19))
  local function line(s,n,c) txt(s,8,8+n*size*1.35,size,c or white) end
  if v.row==0 then
   rect(0,0,W,H,{12,25,36});rect(0,0,W,3,accent)
   txt("KORPS",12,H*.08,H*.32,white)
   txt("MEDICAL DIVISION",12,H*.48,H*.19,accent)
   txt(db.emergency and "EMERGENCIA ATIVA" or "SYNTHEDEN / CENTRAL CLINICA",12,H*.76,H*.12,muted)
   if W>H*4 then txt("SYSTEM ONLINE",W*.72,H*.15,H*.12,accent);txt("PRONTUARIOS  "..#db.patients,W*.72,H*.48,H*.15,white) end
  elseif page=="home" then
   if v.row==1 then
    local sw=W*.25
    local cx,cy,r=sw*.5,H*.47,math.min(sw*.40,H*.40)
    local function ring(rad,c)
     for j=0,47 do local a=j*math.pi/24;rect(cx+math.cos(a)*rad,cy+math.sin(a)*rad,2,2,c) end
    end
    ring(r,{45,78,90});ring(r*.75,{30,55,67})
    local function segment(x1,y1,x2,y2)
     for j=0,20 do rect(cx+(x1+(x2-x1)*j/20)*r,cy+(y1+(y2-y1)*j/20)*r,2,2,muted) end
    end
    for j=0,24 do local a=j*math.pi/12;rect(cx+math.cos(a)*r*.13,cy-r*.55+math.sin(a)*r*.13,2,2,muted) end
    segment(0,-.38,0,.30);segment(-.38,.12,0,-.30);segment(0,-.30,.38,.12);segment(0,.30,-.23,.78);segment(0,.30,.23,.78)
    rect(cx-r,cy-r+(phase%100)*r/50,r*2,2,accent)
    rect(cx+math.cos(phase/15)*r,cy+math.sin(phase/15)*r,4,4,accent)
    txt("BIO-SCAN",8,H*.86,H*.10,muted)
    local rh=H/4
    for i,c in ipairs(cats) do
     local y=(i-1)*rh;rect(sw+3,y+2,W-sw-7,rh-4,{19,34,44});rect(sw+3,y+2,3,rh-4,c.rgb)
     txt(c.name,sw+12,y+rh*.12,math.min(rh*.60,(W-sw)/16),white)
     local n=0;for _,p in ipairs(db.patients) do if p.cat==i then n=n+1 end end
     txt(string.format("%02d",n),W-rh*1.1,y+rh*.12,rh*.55,c.rgb)
    end
   end
  elseif page=="division" then
   line(cats[cat].name,0,accent);line("Prontuarios: "..#list(),1);line("ATENDIMENTO CLINICO UNIVERSAL",2,muted)
   local s=math.floor(math.min(H*.55,W*.2));txt("0"..cat,W-s-8,8,s*.7,accent)
  elseif page=="list" or page=="archive" then
   local a=list();local p=a[index];line("REGISTROS / "..index.." de "..#a,0,accent);line(p and ("#"..p.id.."  "..p.name) or "Nenhum paciente",1);if p then line(p.status,2,muted) end
  elseif page=="new" then line("NOVO PRONTUARIO",0,accent);line(patient.name,1)
  elseif page=="record" then
   if v.col==1 then line("#"..patient.id.." "..patient.name,0,accent);line(patient.status..(patient.admitted and " / INTERNADO" or ""),1);line("D: "..(patient.diagnosis or "-"):sub(1,30),2);line("T: "..(patient.treatment or "-"):sub(1,30),3) end
  elseif page=="status" then line("CLASSIFICACAO CLINICA",0,accent);line(patient.status,1)
  elseif page=="history" then line("HISTORICO / "..index,0,accent);line((patient.history[index] or "Sem registros"):sub(1,45),1)
  elseif page=="emergency" then line("PROTOCOLO DE EMERGENCIA",0,accent);line(db.emergency and "ATIVO" or "INATIVO",1)
  elseif page=="vitals" then
   line("MONITORAMENTO SIMULADO / "..patient.status,0,accent)
   local bpm=patient.status=="CRITICO" and 135 or patient.status=="GRAVE" and 108 or 76
   line("FC "..bpm.." BPM",1)
   for x=0,W-2,3 do local t=(x+phase)%90;local y=H*.76+(t==30 and -H*.22 or t==33 and H*.12 or 0);rect(x,y,3,2,accent) end
  end
  g.updateDisplay(id)
 end
end
local function draw() setup();surfaces();paint() end
local ok,err=pcall(function()
 draw();local timer=os.startTimer(.25)
 while true do
  local e,a,x,y=os.pullEvent()
  if e=="monitor_touch" and a=="back" then local w,h=m.getSize();local i=math.min(2,math.floor((y-1)*3/h))*5+math.min(4,math.floor((x-1)*5/w))+1;if buttons[i] then buttons[i].fn();draw() end
  elseif e=="timer" and a==timer then if page=="vitals" or page=="home" or page=="division" or db.emergency then phase=phase+4;paint() end;timer=os.startTimer(.25) end
 end
end)
if not ok then print(err) end
for _,v in pairs(active) do pcall(g.removeDisplay,v.id) end
