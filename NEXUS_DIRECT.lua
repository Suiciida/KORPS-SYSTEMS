-- KORPS graphical backend / DirectGPU 1.0.19
local G=(function()
 local gpu=peripheral.wrap('back'); if not peripheral.hasType('back','directgpu') then gpu=nil end
 local path='korps_gpu.cfg'; local cfg={}; local active={}
 if fs.exists(path) then local f=fs.open(path,'r'); cfg=textutils.unserialize(f.readAll()) or {}; f.close() end
 local function save() local f=assert(fs.open(path,'w')); f.write(textutils.serialize(cfg)); f.close() end
 local logo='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'
 local treeMask={{21,5},{18,2,21,2,24,6},{14,1,18,5,24,6},{14,2,18,6,25,4,31,3},{11,6,18,5,25,9},{12,4,17,6,24,1,26,2,29,6},{10,2,14,14,29,6},{8,10,19,3,23,1,25,9,36,2},{8,4,13,1,15,3,19,5,25,3,29,5,35,3},{7,7,15,2,18,5,25,9,35,3},{7,5,14,2,18,2,21,2,24,5,30,10},{8,12,21,1,23,5,29,12},{7,8,17,5,23,4,29,12},{4,2,7,7,17,7,26,1,28,4,34,1,36,7},{4,6,11,4,17,7,25,10,37,6},{4,2,7,9,17,5,25,3,30,11},{3,2,7,2,10,12,24,5,30,3,34,9},{1,5,7,3,12,8,21,1,24,1,27,4,34,4,40,4},{1,7,9,2,12,3,16,4,21,1,23,4,28,3,32,10},{2,13,16,19,36,8},{2,2,5,2,10,5,16,3,20,4,26,13,41,3},{1,3,5,3,9,1,12,2,16,8,25,3,29,11,41,4},{1,2,5,5,13,2,16,2,19,11,34,2,38,2,41,5},{4,6,11,5,17,6,24,5,33,11},{0,12,14,4,19,7,27,2,34,10},{0,11,13,5,21,4,35,2,38,4},{1,7,9,6,16,3,21,4,31,2,35,1,38,1,40,2,43,2},{1,10,14,10,31,4,43,2},{0,11,14,3,18,6,29,6,36,5,42,5},{0,2,4,3,8,2,14,2,18,6,29,9,40,2,43,5},{5,11,19,5,31,5,37,2,40,7},{1,5,7,17,30,15},{1,5,11,13,29,2,32,7,40,6},{2,12,17,7,28,3,32,1,35,3,39,7},{1,3,5,5,11,2,18,6,27,3,36,8},{1,3,5,8,19,5,27,2,35,1,37,3,41,3},{4,5,19,5,26,3,33,10},{20,4,25,9,35,4,40,2},{20,4,25,6,35,7},{20,9,35,4},{20,8,38,1},{20,7},{20,6},{20,6},{20,6},{20,6},{20,6},{20,6},{20,6},{20,7},{19,9},{18,10},{17,13},{14,19,36,2},{5,36},{1,16,20,7,31,3}}
 local function getId(n)
  local c=cfg[n]; if not gpu or not c then return end
  for _,id in ipairs(gpu.listDisplays()) do local i=gpu.getDisplayInfo(id); if i.x==c[1] and i.y==c[2] and i.z==c[3] and i.facing==c[4] and i.width==c[5] and i.height==c[6] and i.resolutionMultiplier==c[7] then return id,i end end
  local id=gpu.createDisplayWithResolution(table.unpack(c)); return id,gpu.getDisplayInfo(id)
 end
 local function setup(a)
  if a[1]=='gpu-scan' then
   assert(commands and commands.getBlockInfos,'Command Computer necessario')
   local found={}; local seen={}; local done=0
   for y=27,49 do
    for x=83,102 do
     local blocks=commands.getBlockInfos(x,y,561,x,y,580)
     assert(#blocks==20,'Resposta inesperada do scanner')
     for j,b in ipairs(blocks) do
      if b.name=='computercraft:monitor_advanced' or b.name=='computercraft:monitor_normal' then
       local z=560+j; local i=commands.getBlockInfo(x,y,z); local n=i.nbt or {}; local f=(i.state or {}).facing
       local w,h=tonumber(n.Width),tonumber(n.Height)
       if w and h and tonumber(n.XIndex)==0 and tonumber(n.YIndex)==0 and f then
        local key=x..','..y..','..z
        if not seen[key] then seen[key]=true; found[#found+1]={x,y,z,f,w,h} end
       end
      end
     end
     done=done+20; sleep(0)
    end
    print('SCAN '..done..'/9200 | '..#found..' monitores')
   end
   if #found>0 then local f=assert(fs.open('nexus_scan.db','w')); f.write(textutils.serialize(found)); f.close() end
   for j,v in ipairs(found) do print(j..': '..table.concat(v,' ')) end
   print('Encontrados: '..#found..' / 4'); return true
  end
  if a[1]=='gpu-identify' then
   assert(gpu,'GPU ausente')
   local f=assert(fs.open('nexus_scan.db','r')); local found=textutils.unserialize(f.readAll()); f.close()
   assert(type(found)=='table' and #found==4,'Execute gpu-scan primeiro')
   local made={}
   local ok,err=pcall(function()
    for j,v in ipairs(found) do
     local face=({west='east',east='west'})[v[4]] or v[4]
     local id
     for _,d in ipairs(gpu.listDisplays()) do local i=gpu.getDisplayInfo(d); if i.x==v[1] and i.y==v[2] and i.z==v[3] and i.facing==face then id=d; break end end
     if not id then id=gpu.createDisplayAt(v[1],v[2],v[3],face,v[5],v[6]); assert(type(id)=='number','Falha display '..j); made[#made+1]=id end
     local i=gpu.getDisplayInfo(id)
     gpu.clear(id,8,24,36); gpu.drawText(id,'NEXUS / '..string.format('%02d',j),10,10,185,230,245,'DejaVu Sans',math.max(12,math.floor(i.pixelHeight/4)),'bold'); gpu.updateDisplay(id)
    end
    print('Anote o numero de cada monitor. ENTER encerra.'); read()
   end)
   for _,id in ipairs(made) do pcall(gpu.removeDisplay,id) end
   if not ok then print(tostring(err)) end
   return true
  end
  if a[1]=='gpu-list' then if gpu then for _,id in ipairs(gpu.listDisplays()) do print(textutils.serialize(gpu.getDisplayInfo(id))) end end; return true end
  if a[1]=='gpu-bind' then
   assert(gpu,'GPU ausente'); local n=a[2]; assert(n and peripheral.hasType(n,'monitor'),'Monitor invalido')
   local c={tonumber(a[3]),tonumber(a[4]),tonumber(a[5]),a[6],tonumber(a[7]),tonumber(a[8]),tonumber(a[9]) or 2}
   for _,k in ipairs({1,2,3,5,6,7}) do assert(c[k] and c[k]%1==0,'Coordenadas/dimensoes invalidas') end
   assert(c[5]>=1 and c[5]<=16 and c[6]>=1 and c[6]<=16 and c[7]>=1 and c[7]<=4,'Dimensoes invalidas')
   assert(({north=true,south=true,east=true,west=true,up=true,down=true})[c[4]],'Face invalida')
   for other,v in pairs(cfg) do assert(other==n or v[1]~=c[1] or v[2]~=c[2] or v[3]~=c[3] or v[4]~=c[4],'Posicao ja vinculada') end
   local old=cfg[n]; cfg[n]=c; local ok,id,i=pcall(getId,n); if not ok then cfg[n]=old; error(id) end
   gpu.clear(id,8,14,20); local w=math.floor(i.pixelWidth*.8); local h=math.min(math.floor(w*193/760),math.floor(i.pixelHeight*.5)); w=math.floor(h*760/193)
   if w>0 and h>0 then gpu.loadPNGRegionBytes(id,logo,math.floor((i.pixelWidth-w)/2),math.floor((i.pixelHeight-h)/2),w,h) end
   gpu.updateDisplay(id); save(); print('GPU vinculada: '..n..' / '..id); return true
  elseif a[1]=='gpu-off' then local n=a[2]; if cfg[n] and gpu then local c=cfg[n]; for _,id in ipairs(gpu.listDisplays()) do local i=gpu.getDisplayInfo(id); if i.x==c[1] and i.y==c[2] and i.z==c[3] and i.facing==c[4] then gpu.removeDisplay(id) end end end; cfg[n]=nil; save(); return true end
 end
 local function wrap(n)
  local m=peripheral.wrap(n); if not m then return end
  local w,h=m.getSize(); local rows,prev={},{}; local x,y=1,1; local fg,bg='0','f'; local palette={}; local id,info; local ok,a,b=pcall(getId,n); if ok then id,info=a,b else print('GPU '..n..': '..tostring(a)) end
  local function rgb(c) local v=palette[c]; if not v then local r,g,b=m.getPaletteColor(colors.fromBlit(c)); v={math.floor(r*255+.5),math.floor(g*255+.5),math.floor(b*255+.5)} end; return table.unpack(v) end
  local function blank() return {string.rep(' ',w),string.rep(fg,w),string.rep(bg,w)} end
  local function clear() for j=1,h do rows[j]=blank() end end
  clear(); local q={}
  q.getSize=function() return w,h end
  q.setTextScale=function(s) m.setTextScale(s); w,h=m.getSize(); prev={}; clear() end
  q.getTextScale=m.getTextScale
  q.setCursorPos=function(a,b) x,y=a,b end
  q.setTextColor=function(c) fg=colors.toBlit(c) end
  q.setBackgroundColor=function(c) bg=colors.toBlit(c) end
  q.setPaletteColor=function(c,r,g,b) local k=colors.toBlit(c); local v=g and {math.floor(r*255+.5),math.floor(g*255+.5),math.floor(b*255+.5)} or {math.floor(r/65536)%256,math.floor(r/256)%256,r%256}; local o=palette[k]; if not o or o[1]~=v[1] or o[2]~=v[2] or o[3]~=v[3] then palette[k]=v; if g then m.setPaletteColor(c,r,g,b) else m.setPaletteColor(c,r) end; prev={} end end
  q.clear=clear
  q.blit=function(t,f,b) if y>=1 and y<=h then local l=math.max(1,x); local r=math.min(w,x+#t-1); if l<=r then local row=rows[y]; for i,v in ipairs({t,f,b}) do row[i]=row[i]:sub(1,l-1)..v:sub(l-x+1,r-x+1)..row[i]:sub(r+1) end end end; x=x+#t end
  q.write=function(t) t=tostring(t); q.blit(t,string.rep(fg,#t),string.rep(bg,#t)) end
  local nativeActive=false
  q.native=function(paint,partial)
   if not id then return false end
   local ok,e=pcall(function()
    local pw,ph=info.pixelWidth,info.pixelHeight
    local function R(x,y,w,h,r,g,b) gpu.fillRect(id,math.floor(x*pw/800),math.floor(y*ph/400),math.max(1,math.floor(w*pw/800)),math.max(1,math.floor(h*ph/400)),r,g,b) end
    local function T(t,x,y,size,r,g,b) gpu.drawText(id,tostring(t),math.floor(x*pw/800),math.floor(y*ph/400),r,g,b,'DejaVu Sans Mono',math.max(1,math.floor(size*ph/400)),'bold') end
    local function L(x,y,w) gpu.loadPNGRegionBytes(id,logo,math.floor(x*pw/800),math.floor(y*ph/400),math.floor(w*pw/800),math.max(1,math.floor(w*pw/800*193/760))) end
    local function tree(x,y,w,h,r,g,b) for j,row in ipairs(treeMask) do for k=1,#row,2 do R(x+row[k]*w/48,y+(j-1)*h/56,row[k+1]*w/48,h/56,r,g,b) end end end
    if not partial then gpu.clear(id,8,14,20) end; paint(R,T,L,tree); gpu.updateDisplay(id)
   end); nativeActive=ok; if not ok then prev={}; print('GPU native '..n..': '..tostring(e)) end; return ok
  end
  local function renderGPU(changed)
   local pw,ph=info.pixelWidth,info.pixelHeight; local cw,ch=pw/w,ph/h; local size=math.max(1,math.floor(math.min(ch*.83,cw*1.5))); local font='Monospaced'
   for _,j in ipairs(changed) do local row=rows[j]; local yy=math.floor((j-1)*ch); local hh=math.floor(j*ch)-yy; local k=1
    while k<=w do local c=row[3]:sub(k,k); local z=k; while z<w and row[3]:sub(z+1,z+1)==c do z=z+1 end; local xx=math.floor((k-1)*cw); gpu.fillRect(id,xx,yy,math.floor(z*cw)-xx,hh,rgb(c)); k=z+1 end
    k=1; while k<=w do local c=row[2]:sub(k,k); local z=k; while z<w and row[2]:sub(z+1,z+1)==c do z=z+1 end; local t=row[1]:sub(k,z); local lead=t:match('^%s*'); local txt=t:sub(#lead+1):gsub('%s+$',''); if #txt>0 then local r,g,b=rgb(c); gpu.drawText(id,txt,math.floor((k-1+#lead)*cw),yy,r,g,b,font,size,'plain') end; k=z+1 end
    if j==1 and row[1]:find('K O R P S',1,true) then local lw=math.min(math.floor(cw*11),math.floor(hh*760/193)); local lh=math.floor(lw*193/760); if lh>0 then gpu.loadPNGRegionBytes(id,logo,0,yy,lw,lh) end end
   end
   gpu.updateDisplay(id)
  end
  q.flush=function() if nativeActive then nativeActive=false; return end; local changed={}; for j,row in ipairs(rows) do local key=table.concat(row); if prev[j]~=key then changed[#changed+1]=j; m.setCursorPos(1,j); m.blit(table.unpack(row)); prev[j]=key end end; if id and #changed>0 then local ok,e=pcall(renderGPU,changed); if not ok then print('GPU fallback '..n..': '..tostring(e)); prev={} end end end
  active[n]=q; return q
 end
 return {wrap=wrap,setup=setup,flush=function(n) if active[n] then active[n].flush() end end,forget=function(n) active[n]=nil end}
end)()
if G.setup({...}) then return end
-- KORPS | CC:Tweaked
local CFG='korps_monitors.cfg'
local DB='korps_state.db'
local C=colors
local function load(path,default)
 if not fs.exists(path) then return default end
 local f=fs.open(path,'r'); if not f then return default end
 local raw=f.readAll(); f.close(); local ok,v=pcall(textutils.unserialize,raw)
 return ok and type(v)=='table' and v or default
end
local function save(path,v)
 local f=assert(fs.open(path..'.tmp','w')); f.write(textutils.serialize(v)); f.close()
 if fs.exists(path) then fs.delete(path) end; fs.move(path..'.tmp',path)
end
local roles={'NEXUS','TERMINAL 01','TERMINAL 02','TERMINAL 03'}
-- Fixed network: never assign roles by discovery order.
local config={NEXUS='left',['TERMINAL 01']='monitor_7',['TERMINAL 02']='monitor_6',['TERMINAL 03']='monitor_8'}
save(CFG,config)
local states={'ESTAVEL','DORMENTE','DESPERTANDO','INSTAVEL','CRITICO'}
local profiles={{-196,99,98,94,100,8},{-198,99,100,96,100,2},{-170,97,82,90,98,45},{-145,85,55,65,87,68},{-90,60,20,30,62,90}}
local db=load(DB,{mode=1,logs={'Sistema KORPS inicializado.'}})
if not profiles[db.mode] then db.mode=1 end
if type(db.logs)~='table' then db.logs={} end
local function log(s)
 table.insert(db.logs,1,textutils.formatTime(os.time(),true)..' '..s)
 while #db.logs>30 do table.remove(db.logs) end; save(DB,db)
end
local stages={
 {0,-196,99,98,94,100,8,'ALERTA VERMELHO'},
 {120,-170,94,80,83,96,25,'INSTABILIDADE'},
 {240,-130,81,58,65,85,45,'DESCONGELAMENTO'},
 {360,-90,59,35,43,65,65,'DEGRADACAO'},
 {480,-45,32,15,20,40,85,'FALENCIA CRIOGENICA'},
 {600,-5,12,2,5,15,98,'ESTADO CRITICO'} }
if not db.cryoPatch then
 db.cryoPatch=true; db.failure=true; db.elapsed=0; db.stage=1; db.mode=4
 log('ALERTA VERMELHO: falha criogenica detectada.')
end
db.duration=math.max(10,math.min(86400,tonumber(db.duration) or 600))
db.elapsed=math.max(0,math.min(600,tonumber(db.elapsed) or 0))
db.stage=math.max(1,math.min(6,math.floor(db.elapsed/120)+1))
local function statusName() return db.failure and stages[db.stage or 1][8] or states[db.mode] end
db.passkey=tostring(db.passkey or '731904')
local unlocked=false
local entry=''
local denied=false
local recovery=0
local function access(on)
 unlocked=on; entry=''; denied=false; recovery=on and 20 or 0
end
access(false)
local protocol='korps_replikas'
local function openLink()
 for _,name in ipairs(peripheral.getNames()) do
  if peripheral.hasType(name,'modem') and peripheral.call(name,'isWireless') then if not rednet.isOpen(name) then rednet.open(name) end end
 end
end
local remote=load('replikas_cache.db',{}); local lastReply=-100; local remoteIndex=nil; local pending=nil
local screens={}; local tick=0
openLink()
local function connect()
 for _,r in ipairs(roles) do
  local n=config[r]; local old=screens[r]
  if n and peripheral.isPresent(n) and peripheral.getType(n)=='monitor' and peripheral.call(n,'isColor') then
   if not old then
    local m=G.wrap(n); m.setTextScale(0.5)
    m.setPaletteColor(C.black,0x080e14); m.setPaletteColor(C.gray,0x202d39); m.setPaletteColor(C.lightGray,0x789da9); m.setPaletteColor(C.cyan,0xb9e6f4); m.setPaletteColor(C.blue,0x22566b); m.setPaletteColor(C.lime,0x64e0ac)
    screens[r]={m=m,name=n,page='HOME',buttons={},offset=0}
   end
  else screens[r]=nil end
 end
end
local function put(s,x,y,t,fg,bg)
 local w,h=s.m.getSize(); t=tostring(t)
 if x<1 or x>w or y<1 or y>h then return end
 s.m.setCursorPos(x,y); s.m.setTextColor(fg or C.white); s.m.setBackgroundColor(bg or C.black); s.m.write(t:sub(1,w-x+1))
end
local function center(s,y,t,fg,bg)
 local w=s.m.getSize(); put(s,math.max(1,math.floor((w-#t)/2)+1),y,t,fg,bg)
end
local function line(s,y) local w=s.m.getSize(); put(s,1,y,string.rep('-',w),C.blue) end
local function button(s,x,y,w,label,action)
 local mw,mh=s.m.getSize(); w=math.min(w,mw-x+1); if w<1 or y<1 or y>mh then return end
 put(s,x,y,string.rep(' ',w),C.white,C.gray); put(s,x,y,label:sub(1,w),C.cyan,C.gray)
 s.buttons[#s.buttons+1]={x=x,y=y,w=w,action=action}
end
local function base(s,r,heading)
 local w,h=s.m.getSize(); s.buttons={}
 if db.failure then
  s.m.setPaletteColor(C.black,0x100505); s.m.setPaletteColor(C.gray,0x401515); s.m.setPaletteColor(C.cyan,0xff5555); s.m.setPaletteColor(C.blue,0x963434); s.m.setPaletteColor(C.lightGray,0xe2aaaa); s.m.setPaletteColor(C.red,0xff3333)
 else
  s.m.setPaletteColor(C.black,0x080e14); s.m.setPaletteColor(C.gray,0x202d39); s.m.setPaletteColor(C.cyan,0xb9e6f4); s.m.setPaletteColor(C.blue,0x22566b); s.m.setPaletteColor(C.lightGray,0x789da9)
 end
 s.m.setBackgroundColor(C.black); s.m.clear()
 put(s,1,1,' K O R P S ',C.black,C.cyan); put(s,math.max(14,w-#r+1),1,r,C.cyan)
 line(s,2); center(s,3,db.failure and ('RED ALERT // '..heading) or heading,C.cyan); line(s,h-2); center(s,h-1,db.failure and 'EMERGENCIA // NEXUS EM RISCO' or 'PRESERVAR / PROTEGER / SOBREVIVER',C.lightGray); center(s,h,"NEXUS PRESERVATION INITIATIVE",C.lightGray)
 return w,h
end
local function values()
 if db.failure then
  local i=db.stage or 1; local a=stages[i]; local b=stages[math.min(i+1,#stages)]; local f=i==#stages and 0 or math.max(0,math.min(1,((db.elapsed or 0)-a[1])/(b[1]-a[1])))
  local v={}; for j=2,7 do local n=a[j]+(b[j]-a[j])*f; v[j-1]=j==2 and n or math.floor(n+0.5) end; return v
 end
 local p=profiles[db.mode]; return {p[1]+math.sin(tick/5)*0.4,p[2],p[3],p[4],p[5],p[6]}
end
local function bar(s,x,y,w,label,v)
 put(s,x,y,label..' '..v..'%',C.lightGray); local n=math.floor(w*v/100)
 put(s,x,y+1,string.rep(' ',w),C.white,C.gray); if n>0 then put(s,x,y+1,string.rep(' ',n),C.white,C.cyan) end
end
local tree={ '       .       ', '   .  /|\\  .   ', '    \\/ | \\/    ', ' .---\\ | /---. ', '      \\|/      ', '   .---|---.   ', '       |       ', '       |       ', '      /|\\      ', '   __/ | \\__   ' }
local function emergency(s,w,h,v)
 local mid=math.floor(h/2)
 local warnings={'NEXUS EM PERIGO','NEXUS DESCONGELANDO','FALENCIA CRIOGENICA','DEGRADACAO BIOLOGICA','PRESERVACAO COMPROMETIDA','RISCO DE PERDA DA NEXUS'}
 local msg=warnings[math.floor(tick/15)%#warnings+1]
 for y=mid-4,mid+4 do put(s,1,y,string.rep(' ',w),C.white,C.gray) end
 for _,y in ipairs({mid-4,mid+4}) do put(s,1,y,string.rep(' ',w),C.white,C.red) end
 center(s,mid-3,tick%4<2 and '!!! PERIGO CRITICO !!!' or '<<< ALERTA MAXIMO >>>',C.red)
 center(s,mid-1,msg,C.white,C.red)
 center(s,mid+1,'TEMPO LIMITE ESGOTADO',C.red)
 center(s,mid+3,string.format('TEMP %.1f C | INTEGRIDADE %d%%',v[1],v[2]),C.white)
end
local function nexus(s,r)
 if r=='NEXUS' and s.m.native then
  local v=values(); local alert=db.failure; local rr,gg,bb=95,190,215; if alert then rr,gg,bb=245,65,65 end
  local signature=tostring(alert)..':'..statusName()
  local full=s.nativeSignature~=signature
  local ok=s.m.native(function(R,T,L,tree)
   if full then
    R(0,0,800,400,8,14,20); R(0,0,800,52,15,29,42); R(0,0,800,3,rr,gg,bb); L(14,8,145); T('NEXUS / NX-001',190,12,22,rr,gg,bb); T('LIFE PRESERVATION',190,34,12,170,195,205)
    R(12,62,294,282,16,29,40); R(318,62,470,282,16,29,40)
    tree(40,76,236,232,rr,gg,bb); T('BIO-SCAN / NX-001',32,315,14,170,195,205)
   end
   R(318,62,470,282,16,29,40); T(string.format('TEMPERATURA  %.1f C',v[1]),332,72,22,rr,gg,bb)
   local labels={'INTEGRIDADE BIOLOGICA','ESTABILIDADE','FLUIDO CRIOGENICO','RAIZES','ATIVIDADE CELULAR'}
   for i,label in ipairs(labels) do local y=109+(i-1)*44; T(label,332,y,14,190,220,230); T(v[i+1]..'%',710,y,14,rr,gg,bb); R(332,y+19,440,8,35,52,65); if v[i+1]>0 then R(332,y+19,440*v[i+1]/100,8,rr,gg,bb) end end
   R(12,346,776,42,15,29,42); T(statusName(),24,351,20,rr,gg,bb)
   if alert then local remain=math.max(0,db.duration*(1-db.elapsed/600)); T(string.format('%02d:%02d',math.floor(remain/60),math.floor(remain)%60),650,351,22,rr,gg,bb) else T('PRESERVACAO ATIVA',490,355,15,rr,gg,bb) end
   R(24,379,752,3,35,52,65); R(24+(math.floor(os.epoch('utc')/30)%700),379,52,3,rr,gg,bb)
  end,not full)
  if ok then s.nativeSignature=signature; return end; s.nativeSignature=nil
 end
 local w,h=base(s,r,'NEXUS // LIFE PRESERVATION'); local v=values(); local status=db.mode>=4 and C.red or C.lime
 local x=math.floor(w*0.36)+1; local bw=w-x-1
 if w>=48 and h>=22 then
  for i,t in ipairs(tree) do put(s,math.max(1,math.floor((x-#t)/2)),5+i,t,i==tick%#tree+1 and C.white or C.cyan) end
  put(s,2,17,'BIO-SCAN NX-001',C.lightGray)
 else x=2; bw=w-3 end
 put(s,x,5,string.format('TEMP: %.1f C',v[1]),C.cyan)
 local labels={'Integridade biologica','Estabilidade','Fluido criogenico','Raizes','Atividade celular'}
 for i,l in ipairs(labels) do if 5+i*2+1<h-4 then bar(s,x,5+i*2,bw,l,v[i+1]) end end
 local gy=h-7; if gy>17 then
  for j=1,w-2 do local a=math.floor((math.sin((j+tick)/3)+1)*1.4); put(s,j+1,gy+a,'*',C.cyan) end
 end
 if db.failure then
  put(s,2,h-5,string.format('RESTANTE: %02d:%02d / %02d:%02d',math.floor(math.max(0,db.duration*(1-db.elapsed/600))/60),math.floor(math.max(0,db.duration*(1-db.elapsed/600))%60),math.floor(db.duration/60),math.floor(db.duration%60)),C.cyan)
 end
 center(s,h-3,'CRIOESTASE: '..statusName(),status)
 if r=='NEXUS' and db.failure and db.elapsed>=600 then emergency(s,w,h,v) end
end
local pages={'NEXUS','AEGIS','ARQUIVOS','PESSOAL','PESQUISAS','SISTEMA'}
local function intrusion(s)
 local w,h=s.m.getSize(); s.buttons={}
 s.m.setPaletteColor(C.black,0x100505); s.m.setPaletteColor(C.red,0xff3333)
 s.m.setBackgroundColor(C.black); s.m.clear()
 local function banner(y,t)
  put(s,1,y,string.rep(' ',w),C.white,C.red); center(s,y,t,C.white,C.red)
 end
 banner(1,' KORPS // SECURITY BREACH ')
 local mid=math.floor(h/2)
 center(s,mid-5,tick%4==0 and '!! S1STEMA C0MPR0MET1D0 !!' or '!! SISTEMA COMPROMETIDO !!',C.red)
 center(s,mid-3,'ORIGEM: DESCONHECIDA',C.white)
 center(s,mid-2,'IDENTIDADE: [ NAO IDENTIFICADA ]',C.lightGray)
 center(s,mid,'CONTROLE CRIOGENICO INTERCEPTADO',C.red)
 center(s,mid+1,'PROTOCOLOS DE PRESERVACAO VIOLADOS',C.white)
 center(s,mid+3,'ALVO: NEXUS / NX-001',C.red)
 center(s,mid+4,'OBJETIVO: DESTRUICAO DA NEXUS',C.white)
 put(s,2,h-4,string.rep('-',w-2),C.red); put(s,2+tick%math.max(1,w-2),h-4,'#',C.white)
 center(s,h-3,'LEGACY ACCESS: TERMINAL 02',C.lightGray)
 banner(h-2,'ACESSO LOCAL BLOQUEADO')
 center(s,h,'UNKNOWN SIGNAL // '..string.format('%04X',(tick*7919)%65536),C.red)
end
local function legacy(s)
 local w,h=s.m.getSize(); s.buttons={}
 s.m.setPaletteColor(C.black,0x080e14); s.m.setPaletteColor(C.cyan,0xb9e6f4); s.m.setPaletteColor(C.gray,0x202d39); s.m.setPaletteColor(C.lightGray,0x789da9); s.m.setPaletteColor(C.blue,0x22566b)
 s.m.setBackgroundColor(C.black); s.m.clear()
 local function band(x,y,bw,t,fg,bg)
  put(s,x,y,string.rep(' ',bw),fg,bg)
  put(s,x+math.max(0,math.floor((bw-#t)/2)),y,t:sub(1,bw),fg,bg)
 end
 local function tile(x,y,bw,bh,t,action,fg,bg)
  for j=0,bh-1 do
   band(x,y+j,bw,j==math.floor(bh/2) and t or '',fg,bg)
   s.buttons[#s.buttons+1]={x=x,y=y+j,w=bw,action=action}
  end
 end
 band(1,1,w,'K O R P S  /  LEGACY ACCESS',C.black,C.cyan); line(s,2)
 if not unlocked then
  center(s,4,'AUTENTICACAO // SETOR INFERIOR',C.cyan)
  local slots={}; for i=1,8 do slots[i]=i<=#entry and '*' or (i==#entry+1 and tick%2==0 and '_' or '.') end
  band(3,6,w-4,table.concat(slots,'  '),C.white,C.gray)
  center(s,8,denied and 'ACESSO NEGADO - TENTE NOVAMENTE' or 'INSIRA SUA PASS-KEY',denied and C.red or C.lightGray)
  local bw=math.floor((w-8)/3); local bh=math.max(1,math.min(4,math.floor((h-13)/4)-1)); local labels={'1','2','3','4','5','6','7','8','9','DEL','0','OK'}
  for i,k in ipairs(labels) do
   local x=3+((i-1)%3)*(bw+2); local y=10+math.floor((i-1)/3)*(bh+1)
   tile(x,y,bw,bh,k=='DEL' and 'APAGAR' or k=='OK' and 'CONFIRMAR' or k,'PK_'..k,k=='OK' and C.black or C.cyan,k=='OK' and C.cyan or C.gray)
  end
  tile(3,h-2,w-4,2,'< RETORNAR','PK_BACK',C.lightGray,C.gray); return
 end
 if recovery>0 then
  local mid=math.floor(h/2); local f=1-recovery/20
  center(s,mid-4,'ACESSO VALIDADO',C.lime)
  center(s,mid-2,({'BUSCANDO SETOR','RESTABELECENDO LINK','SINCRONIZANDO CAPSULAS','RECUPERANDO SINAIS VITAIS'})[math.min(4,math.floor(f*4)+1)],C.cyan)
  band(5,mid,w-8,'',C.white,C.gray); put(s,5,mid,string.rep(' ',math.floor((w-8)*f)),C.white,C.cyan)
  center(s,mid+2,string.format('%03d%%',math.floor(f*100)),C.white); return
 end
 center(s,3,'SETOR CRIOGENICO SUBTERRANEO',C.cyan)
 local cw=math.floor((w-5)/2); local gy=math.floor(h*0.55); local gh=math.max(5,math.min(9,h-gy-7)); local now=os.clock()
 for i,name in ipairs({'NERINE','LIEBE'}) do
  local x=2+(i-1)*(cw+2); local bpm=(i==1 and 48 or 36)+math.floor(math.sin(now/5+i)*2)
  band(x,5,cw,name,C.black,C.cyan)
  band(x,7,cw,'CRIOGENIA DESATIVADA',C.white,C.red)
  band(x,9,cw,string.format('%02d BPM',bpm),C.lime,C.gray)
  band(x,11,cw,'SINAL VITAL DETECTADO',C.lime,C.black)
  for y=gy,gy+gh-1 do put(s,x,y,string.rep(y%2==0 and '.' or ' ',cw),C.blue) end
  local mid=gy+math.floor(gh/2); local prev=mid; local sweep=math.floor(now*8)%cw
  for j=0,cw-1 do
   local p=((j-sweep)%cw)%math.max(8,math.floor(480/bpm)); local dy= p==2 and -1 or p==3 and -math.floor(gh/2) or p==4 and math.floor((gh-1)/2) or p==5 and -1 or 0
   local yy=mid+dy; local col=((sweep-j)%cw)<math.floor(cw*0.75) and C.lime or C.blue
   for y=math.min(prev,yy),math.max(prev,yy) do put(s,x+j,y,y==yy and '-' or '|',col) end
   prev=yy
  end
  put(s,x+sweep,gy,'v',C.white)
  band(x,gy+gh,cw,'ECG / LINK ATIVO',C.lightGray,C.black)
 end
 center(s,h-5,'ACESSO AUTORIZADO // ANDAR INFERIOR',C.lime)
 tile(3,h-2,w-4,2,'< SAIR / BLOQUEAR ACESSO','PK_BACK',C.lightGray,C.gray)
end
local function auxiliary(s,r)
 if r=='TERMINAL 03' and db.intrusion then intrusion(s); return end
 local w,h=base(s,r,r=='TERMINAL 01' and 'AEGIS / PRESERVACAO' or 'NETWORK / SEGURANCA')
 local v=values()
 if r=='TERMINAL 01' then
  center(s,5,'NX-001 / INTEGRIDADE',C.cyan)
  bar(s,2,7,w-2,'Biologica',v[2])
  bar(s,2,10,w-2,'Raizes',v[5])
  bar(s,2,13,w-2,'Estabilidade',v[3])
  center(s,h-5,db.failure and 'PRESERVACAO EM RISCO' or 'PRESERVACAO ATIVA',db.failure and C.red or C.lime)
 else
  center(s,5,'LINKS / REDE INTERNA',C.cyan)
  for i,role in ipairs(roles) do
   put(s,2,6+i*2,role,C.lightGray)
   local online=screens[role]~=nil
   put(s,math.max(17,w-9),6+i*2,online and 'ONLINE' or 'OFFLINE',online and C.lime or C.red)
  end
  center(s,h-5,db.failure and 'ALERTA CRIOGENICO' or 'REDE OPERACIONAL',db.failure and C.red or C.lime)
 end
 local width=math.max(1,w-4)
 put(s,3,h-4,string.rep('-',width),C.blue)
 put(s,3+tick%width,h-4,'>',C.cyan)
 center(s,h-3,({'|','/','-','\\'})[tick%4+1]..' MONITORAMENTO ATIVO',C.lightGray)
end
local function terminal(s,r)
 if r~='TERMINAL 02' then auxiliary(s,r); return end
 if r=='TERMINAL 02' and s.page=='LEGACY' then legacy(s); return end
 if s.page=='NEXUS' then nexus(s,r); button(s,1,4,10,'< VOLTAR','HOME'); return end
 local main=r=='TERMINAL 02'
 local w,h=base(s,r,s.page=='HOME' and (main and 'CENTRAL COMMAND // PRINCIPAL' or 'ESTACAO AUXILIAR') or s.page)
 if s.page=='HOME' then
  if main then
   local v=values(); local status=db.mode>=4 and C.red or C.lime
   put(s,2,5,'NEXUS: '..statusName(),status)
   put(s,2,6,string.format('TEMP: %.1f C | INTEGRIDADE: %d%%',v[1],v[2]),C.cyan)
   local cw=math.floor((w-7)/3)
   for i,p in ipairs(pages) do button(s,2+((i-1)%3)*(cw+2),8+math.floor((i-1)/3)*2,cw,p,p) end
   button(s,2,12,w-2,'LEGACY ACCESS / PASS-KEY','PASSKEY')
   button(s,2,14,w-2,'REPLIKAS / '..(tick-lastReply<30 and 'ONLINE' or 'OFFLINE'),'REPLIKAS')
   if h>=25 then put(s,2,16,'REGISTROS OPERACIONAIS',C.cyan) end
   for i=1,math.min(5,h-20,#db.logs) do put(s,2,16+i,db.logs[i],C.lightGray) end
   center(s,h-5,({'|','/','-','\\'})[tick%4+1]..' LINK ATIVO',C.lightGray)
   center(s,h-4,db.failure and 'A HUMANIDADE ESTA AMEACADA.' or 'A HUMANIDADE SOB NOSSA PROTECAO.',C.cyan)
   return
  end

 end
 button(s,1,4,10,'< VOLTAR','HOME')
 if s.page=='REPLIKAS' then
  local live=tick-lastReply<30
  put(s,2,6,live and 'LINK ONLINE' or 'OFFLINE / DADOS DESATUALIZADOS',live and C.lime or C.red)
  local records=remote.records or {}
  put(s,2,7,'REGISTROS: '..#records..' | '..(remote.intrusion and 'INVASAO' or 'PRESERVACAO'),remote.intrusion and C.red or C.cyan)
  local r=records[remoteIndex or 0]
  if r then
   local function fmt(v) if type(v)=='table' then return table.concat(v,', ') end; return tostring(v or '-') end
   local lines={r.name..' / '..r.id,'CATEGORIA: '..fmt(r.category),'PRONOMES: '..fmt(r.pronouns),'PROTESES: '..fmt(r.prostheses),'ANATOMIA: '..fmt(r.speciesParts),'DNA: '..fmt(r.speciesDNA),'IRMA: '..fmt(r.siblingId),'COMPLEMENTARIDADE: '..fmt(r.siblingNotes),'MODELO: '..r.model,'GERACAO: '..r.generation,'FUNCAO: '..r.role,'CAPSULA: '..r.capsule,'ESTADO: '..r.state,'TEMPERATURA: '..r.temp..' C','BPM: '..r.bpm,'INTEGRIDADE: '..r.integrity..'%','ESTABILIDADE: '..r.stability..'%','OBS: '..fmt(r.notes),'ASCLEPIUS: '..fmt(r.clinicalNotes)}
   local limit=math.max(1,h-(h>=36 and 20 or 13)); s.maxOffset=math.max(0,#lines-limit)
   for i=1,limit do if lines[i+s.offset] then put(s,2,8+i,lines[i+s.offset],C.white) end end
   if h>=36 then local wave={0,0,1,0,-1,3,-2,0,1,0}; for x=3,w-3 do local dy=r.bpm>0 and (wave[(x-tick)%math.max(10,math.floor(300/math.max(1,r.bpm)))+1] or 0) or 0; put(s,x,h-7-dy,'*',C.lime) end end
   button(s,2,h-3,14,'< REGISTROS','RP_LIST'); button(s,18,h-3,8,'SUBIR','PREV'); button(s,28,h-3,9,'DESCER','NEXT')
  else
   local cap=math.max(1,h-13); s.maxOffset=math.max(0,#records-cap); s.offset=math.min(s.offset,s.maxOffset)
   for i=1,cap do local idx=i+s.offset; local v=records[idx]; if v then button(s,2,8+i,w-3,v.id..' / '..v.name..' / '..v.state,'RP_'..idx) end end
   button(s,2,h-3,12,'< ANTERIOR','PREV'); button(s,w-12,h-3,12,'PROXIMO >','NEXT')
  end
  return
 end
 local lines={}
 if s.page=='AEGIS' then lines={'DIRETRIZ PRIMARIA','Proteger a NEXUS.','Preservar a humanidade.','','Diretriz: preservacao integral.','Prioridade: NX-001.','Estado NEXUS: '..statusName()}
 elseif s.page=='ARQUIVOS' then lines={'ARQUIVO NX-001','A NEXUS e o centro de tudo.','A KORPS existe para protege-la.','A arvore representa a salvacao','do mundo e da humanidade.','','REGISTROS DO SISTEMA'}; for _,l in ipairs(db.logs) do lines[#lines+1]=l end
 elseif s.page=='PESSOAL' then lines={'CADASTRO DE MEMBROS','Nenhum registro cadastrado.','Nenhum registro adicional disponivel.'}
 elseif s.page=='PESQUISAS' then lines={'PROJETO NX-001','Preservacao criogenica da NEXUS.','Monitoramento criogenico.','Controle criogenico central.'}
 elseif s.page=='SISTEMA' then
  lines={'REDE INTERNA / DIAGNOSTICO'}; for _,role in ipairs(roles) do lines[#lines+1]=role..': '..(screens[role] and 'ONLINE' or 'OFFLINE') end
  if main and not db.intrusion then
   put(s,2,12,'CONTROLE CRIOGENICO',C.cyan)
   for i,st in ipairs(states) do button(s,2,12+i,w-3,(not db.failure and db.mode==i and '> ' or '  ')..st,'MODE'..i) end
   button(s,2,19,w-3,'INICIAR FALHA CRIOGENICA','FAILURE')
   button(s,2,21,w-3,'RESTAURAR CRIOESTASE','RESTORE')
  else put(s,2,12,db.intrusion and 'CONTROLE BLOQUEADO' or 'CONTROLE: TERMINAL 02',C.lightGray) end
 end
 local limit=s.page=='SISTEMA' and math.min(6,h-10) or h-10
 for i=1,limit do if lines[i+s.offset] then put(s,2,5+i,lines[i+s.offset],C.white) end end
 if #lines>limit then button(s,2,h-3,10,'< ANTERIOR','PREV'); button(s,w-10,h-3,10,'PROXIMO >','NEXT') end
 s.maxOffset=math.max(0,#lines-limit)
end
connect()
for _,s in pairs(screens) do s.m.setBackgroundColor(C.black); s.m.clear(); local w,h=s.m.getSize(); center(s,math.floor(h/2),'K O R P S',C.cyan); center(s,math.floor(h/2)+2,'INITIALIZING LIFE PRESERVATION',C.lightGray) end
for frame=1,8 do
 for _,s in pairs(screens) do
  local w,h=s.m.getSize(); local bw=w-8
  put(s,5,math.floor(h/2)+4,string.rep(' ',bw),C.white,C.gray)
  put(s,5,math.floor(h/2)+4,string.rep(' ',math.floor(bw*frame/8)),C.white,C.cyan)
 end
 for _,s in pairs(screens) do s.m.flush() end
 sleep(0.15)
end
local function render()
 for _,r in ipairs(roles) do local s=screens[r]; if s then local ok,err=pcall(function() if r=='NEXUS' then nexus(s,r) else terminal(s,r) end; s.m.flush() end); if not ok then print(r..': '..tostring(err)); screens[r]=nil end end end
end
render(); local timer=os.startTimer(0.15); local lastTick=os.epoch('utc')
local selected=1
local editing=false
local buffer=''
local notice=''
local options={'RESTAURAR ESTABILIDADE','INICIAR INSTABILIDADE','DURACAO DA FALHA','PAUSAR / RETOMAR','REINICIAR DEGRADACAO','ATIVAR INVASAO / NEXUS','ENCERRAR INVASAO','ALTERAR PASS-KEY','BLOQUEAR SETOR INFERIOR','INVADIR REPLIKAS','INVASAO GERAL','ENCERRAR INVASAO REPLIKAS'}
local function panel()
 local w,h=term.getSize()
 term.setBackgroundColor(C.black); term.setTextColor(C.cyan); term.clear()
 local function row(y,t,col,bg)
  if y>h then return end
  term.setCursorPos(1,y); term.setBackgroundColor(bg or C.black); term.setTextColor(col or C.white); term.clearLine(); term.write(t:sub(1,w))
 end
 row(1,' KORPS // CONTROLE ADMINISTRATIVO',C.black,C.cyan)
 row(3,'NEXUS: '..statusName(),db.failure and C.red or C.lime)
 row(4,string.format('Duracao: %ds | Progresso: %d%%',db.duration,math.floor(db.elapsed/6)),C.lightGray)
 row(5,db.intrusion and 'INVASAO ATIVA // TERMINAL 03' or (db.paused and 'PROGRESSAO PAUSADA' or 'CONTROLE OPERACIONAL'),C.lightGray)
 local start=math.max(1,selected-8); for i=start,math.min(#options,start+8) do local t=options[i]; row(7+i-start,(selected==i and '> ' or '  ')..t,selected==i and C.black or C.cyan,selected==i and C.cyan or C.black) end
 row(16,editing and ((editing=='passkey' and 'Nova chave: ' or 'Segundos (10-86400): ')..buffer..'_') or 'W/S ou setas | ENTER | Clique',C.white)
 row(17,notice,C.lightGray)
 row(18,'Ctrl+T: sair | Rede fixa',C.gray)
 term.setBackgroundColor(C.black)
end
local function activate()
 if selected==1 then db.intrusion=false; db.failure=false; db.mode=1; db.elapsed=0; db.stage=1; db.paused=false; log('ADMIN: crioestase restaurada.')
 elseif selected==2 or selected==5 then db.failure=true; db.mode=4; db.elapsed=0; db.stage=1; db.paused=false; log('ADMIN: falha criogenica iniciada.')
 elseif selected==3 then editing='duration'; buffer=''; notice='Informe a duracao em segundos.'
 elseif selected==4 then db.paused=not db.paused; log(db.paused and 'ADMIN: progressao suspensa.' or 'ADMIN: progressao retomada.')
 elseif selected==6 then
  db.intrusion=true
  if not db.failure then db.failure=true; db.mode=4; db.elapsed=0; db.stage=1 end
  db.paused=false; log('SEGURANCA: origem desconhecida. Controle criogenico violado.')
 elseif selected==7 then db.intrusion=false; log('SEGURANCA: acesso local restabelecido.')
 elseif selected==8 then editing='passkey'; buffer=''; notice='Chave numerica de 4 a 8 digitos.'
 elseif selected==9 then access(false); if screens['TERMINAL 02'] then screens['TERMINAL 02'].page='HOME' end; log('ADMIN: setor inferior bloqueado.')
 elseif selected>=10 then
  if tick-lastReply>=30 then notice='REPLIKAS OFFLINE: comando nao enviado.' else
   pending=tostring(os.epoch('utc')); rednet.send(66,{kind='control',id=pending,on=selected~=12},protocol); notice='Aguardando confirmacao.'
   if selected==11 then db.intrusion=true; if not db.failure then db.failure=true; db.mode=4; db.elapsed=0; db.stage=1 end; db.paused=false; log('SEGURANCA: invasao geral iniciada.') end
  end
 end
 save(DB,db); render(); panel()
end
panel()
while true do
 local e,a,b,c=os.pullEvent()
 if e=='timer' and a==timer then local now=os.epoch('utc'); local dt=math.max(0,(now-lastTick)/1000); lastTick=now; timer=os.startTimer(0.15); tick=tick+1; recovery=math.max(0,recovery-1)
  if db.failure and not db.paused and (db.elapsed or 0)<600 then
   db.elapsed=math.min(600,(db.elapsed or 0)+dt*600/db.duration)
   local i=db.stage or 1
   local nextStage=math.min(6,math.floor(db.elapsed/120)+1)
   if nextStage>i then db.stage=nextStage; db.mode=db.stage>=5 and 5 or 4; log('NEXUS: '..statusName())
   elseif tick%10==0 or db.elapsed>=600 then save(DB,db) end
  end
  if tick%10==0 then openLink(); rednet.send(66,{kind='query'},protocol) end
  connect(); render(); if tick%4==0 then panel() end
 elseif e=='rednet_message' and a==66 and c==protocol and type(b)=='table' then
  if b.kind=='snapshot' and type(b.records)=='table' then remote=b; lastReply=tick; save('replikas_cache.db',remote)
  elseif b.kind=='ack' and pending and b.id==pending then pending=nil; notice='REPLIKAS: comando confirmado.' end
 elseif e=='char' and editing then
  if a:match('^%d$') and #buffer<(editing=='passkey' and 8 or 5) then buffer=buffer..a end; panel()
 elseif e=='key' then
  if editing then
   if a==keys.backspace then buffer=buffer:sub(1,-2)
   elseif a==keys.escape then editing=false; notice='Edicao cancelada.'
   elseif a==keys.enter and editing=='passkey' then if #buffer>=4 then db.passkey=buffer; editing=false; access(false); notice='PASS-KEY atualizada.'; save(DB,db) else notice='Minimo 4 digitos.' end
   elseif a==keys.enter then local n=tonumber(buffer); if n and n>=10 and n<=86400 then db.duration=n; editing=false; notice='Duracao atualizada.'; log('ADMIN: duracao '..n..'s.'); render() else notice='Valor invalido.' end end
  elseif a==keys.up or a==keys.w then selected=(selected-2)%#options+1
  elseif a==keys.down or a==keys.s then selected=selected%#options+1
  elseif a==keys.enter then activate() end
  panel()
 elseif e=='mouse_click' and not editing and c>=7 and c<=15 then selected=math.max(1,selected-8)+c-7; if options[selected] then activate() end
 elseif e=='peripheral' or e=='peripheral_detach' or e=='monitor_resize' then
  if e=='peripheral_detach' then for r,s in pairs(screens) do if s.name==a then screens[r]=nil end end end
  connect(); render()
 elseif e=='monitor_touch' then
  for r,s in pairs(screens) do if r=='TERMINAL 02' and s.name==a then
   for _,bt in ipairs(s.buttons) do if c==bt.y and b>=bt.x and b<bt.x+bt.w then
    local mode=tonumber(bt.action:match('^MODE(%d)$'))
    if r=='TERMINAL 02' and bt.action=='PASSKEY' then entry=''; denied=false; s.page='LEGACY'
    elseif r=='TERMINAL 02' and bt.action:sub(1,3)=='PK_' then
     local k=bt.action:sub(4)
     if k=='BACK' then access(false); s.page='HOME'
     elseif k=='DEL' then entry=entry:sub(1,-2); denied=false
     elseif k=='OK' then if entry==db.passkey then access(true); log('LEGACY: setor inferior autorizado.') else entry=''; denied=true end
     elseif k:match('^%d$') and #entry<8 then entry=entry..k; denied=false end
    elseif bt.action=='FAILURE' and r=='TERMINAL 02' then db.failure=true; db.paused=false; db.elapsed=0; db.stage=1; db.mode=4; log('ALERTA VERMELHO: falha reiniciada.')
    elseif bt.action=='RESTORE' and r=='TERMINAL 02' then db.failure=false; db.paused=false; db.elapsed=0; db.stage=1; db.mode=1; log('Crioestase restaurada.')
    elseif mode then if r=='TERMINAL 02' and profiles[mode] then db.failure=false; db.paused=false; db.mode=mode; log('Estado: '..states[mode]) end
    elseif bt.action=='RP_LIST' then remoteIndex=nil; s.offset=0
    elseif bt.action:match('^RP_%d+$') then remoteIndex=tonumber(bt.action:sub(4)); s.offset=0
    elseif bt.action=='REPLIKAS' then s.page='REPLIKAS'; remoteIndex=nil; s.offset=0
    elseif bt.action=='NEXT' then s.offset=math.min(s.maxOffset or 0,s.offset+1)
    elseif bt.action=='PREV' then s.offset=math.max(0,s.offset-1)
    else s.page=bt.action; s.offset=0 end
    break
   end end
  end end; render()
 end
end
