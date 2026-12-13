local mask={
{28,35},
{9,19,22,36,42,50},
{8,19,21,37,42,51},
{7,19,20,38,42,52},
{6,19,20,39,42,53},
{5,19,21,40,42,54},
{4,15,22,40,42,55},
{4,14,23,40,43,55},
{3,13,24,39,48,55},
{2,12,49,55},
{1,11,16,39,49,55},
{0,10,16,40,49,55},
{0,9,16,41,49,55},
{0,9,16,42,49,55},
{0,10,16,27,32,43,49,55},
{0,11,16,27,33,44,49,55},
{1,12,17,27,34,45,48,55},
{2,13,18,27,35,46,47,55},
{3,14,19,27,36,46,47,55},
{4,15,20,27,37,46,47,55},
{4,16,20,28,38,46,47,55},
{4,17,20,28,47,55},
{5,18,20,28,46,55},
{6,19,20,30,45,55},
{7,19,20,31,44,55},
{8,19,20,32,43,54},
{9,19,20,33,42,53},
{10,19,20,34,42,52},
{11,19,20,35,42,51},
{11,19,20,36,42,50},
{12,18,20,37,42,49},
{27,37},
{28,37},
{28,37},
{28,37},
{27,37},
{26,37},
{26,37},
{26,37},
{27,37}
}
local args={...}
local gpu=peripheral.find("directgpu")
assert(gpu,"DirectGPU ausente")
local ids=gpu.listDisplays()
local id=tonumber(args[1])
if args[1]=="bind" then
 local x,y,z=tonumber(args[2]),tonumber(args[3]),tonumber(args[4])
 assert(x and y and z and args[5],"startup bind X Y Z north/south/east/west")
 id=gpu.createDisplayAt(x,y,z,args[5],6,4)
elseif not id and fs.exists("korps_room_display.cfg") then
 local f=fs.open("korps_room_display.cfg","r"); id=tonumber(f.readLine()); f.close()
elseif not id and #ids==1 then id=ids[1] end
if id then local ok,v=pcall(gpu.getDisplayInfo,id); if not ok or not v then id=nil end end
if args[1]=="front" and id then
 local old=id
 if not old and fs.exists("korps_room_display.cfg") then local f=fs.open("korps_room_display.cfg","r"); old=tonumber(f.readLine()); f.close() end
 local i=old and gpu.getDisplayInfo(old)
 assert(i,"Display anterior nao encontrado")
 local opposite={north="south",south="north",east="west",west="east"}
 local face=assert(opposite[i.facing],"Orientacao desconhecida")
 local new=gpu.createDisplayAt(i.x,i.y,i.z,face,i.width,i.height)
 assert(type(new)=="number" and new~=old,"Falha ao criar display frontal")
 gpu.removeDisplay(old); id=new
end
if not id and commands then
 local x,y,z=commands.getBlockPosition()
 local own=commands.getBlockInfo(x,y,z)
 local face=own.state and own.state.facing
 local dirs={north={0,-1},south={0,1},east={1,0},west={-1,0}}
 local d=dirs[face]
 assert(d,"Orientacao do computador indisponivel")
 local bx,bz=x-d[1],z-d[2]
 local b=commands.getBlockInfo(bx,y,bz)
 assert(b.name and b.name:find("monitor"),"Monitor nao encontrado atras")
 local st=b.state or {}
 local mf=st.facing or face
 local md=assert(dirs[mf],"Orientacao do monitor invalida")
 local rx,rz=-md[2],md[1]
 local function same(xx,yy,zz)
  local v=commands.getBlockInfo(xx,yy,zz)
  return v.name==b.name and v.state and v.state.facing==mf
 end
 local by=y
 for i=1,3 do if same(bx,by-1,bz) then by=by-1 else break end end
 for i=1,5 do if same(bx-rx,by,bz-rz) then bx,bz=bx-rx,bz-rz else break end end
 for j=0,3 do for i=0,5 do assert(same(bx+i*rx,by+j,bz+i*rz),"Monitor 6x4 nao confirmado") end end
 local opposite={north="south",south="north",east="west",west="east"}
 local target=opposite[mf]
 for _,candidate in pairs(gpu.listDisplays()) do
  local ok,v=pcall(gpu.getDisplayInfo,candidate)
  if ok and v and v.x==bx and v.y==by and v.z==bz and v.facing==target and v.width==6 and v.height==4 then id=candidate; break end
 end
 if not id then id=gpu.createDisplayAt(bx,by,bz,target,6,4) end
end
assert(id,"Use startup bind X Y Z face ou startup ID")
local ok,info=pcall(gpu.getDisplayInfo,id)
assert(ok and info,"Display indisponivel apos vinculacao: "..tostring(id))
if args[1]=="hd" and gpu.createDisplayWithResolution then
 local ok,new=pcall(gpu.createDisplayWithResolution,info.x,info.y,info.z,info.facing,info.width,info.height,2)
 if ok and type(new)=="number" and new~=id then gpu.removeDisplay(id); id=new; info=assert(gpu.getDisplayInfo(id)) else print("HD indisponivel; mantendo display atual") end
end
local f=fs.open("korps_room_display.cfg","w"); f.writeLine(tostring(id)); f.close()
local w,h=info.pixelWidth,info.pixelHeight
assert(w>0 and h>0,"Resolucao invalida")
local function rect(x,y,ww,hh,r,g,b)
 local x2,y2=math.min(w,math.floor(x+ww+.5)),math.min(h,math.floor(y+hh+.5))
 x,y=math.max(0,math.floor(x+.5)),math.max(0,math.floor(y+.5))
 if x2>x and y2>y then gpu.fillRect(id,x,y,x2-x,y2-y,r,g,b) end
end
local sx=math.min(w*.86/55,h*.70/40*1.65)
local sy=sx/1.65
local cx,cy=w/2,h/2
local t=0
local last=os.epoch("utc")
local function frame()
 local c,s=math.cos(t),math.sin(t)
 local depth=3*sy*s
 gpu.clear(id,5,10,16)
 rect(w*.08,h*.09,w*.84,1,21,38,49)
 rect(w*.08,h*.91,w*.84,1,21,38,49)
 for y,row in ipairs(mask) do
  local yy=cy+(y-21)*sy
  for k=1,#row,2 do
   local a=cx+(row[k]-27.5)*sx*c
   local b=cx+(row[k+1]-27.5)*sx*c
   local l,r=math.min(a,b),math.max(a,b)
   local shade=math.floor(75+65*math.abs(s))
   rect(l-math.abs(depth)/2,yy,r-l+math.abs(depth),sy,shade,shade+12,shade+22)
  end
 end
 local front=depth*(c>=0 and 1 or -1)/2
 for y,row in ipairs(mask) do
  local yy=cy+(y-21)*sy
  local shade=math.floor(190+35*math.abs(c)+15*math.sin(y/40*math.pi))
  for k=1,#row,2 do
   local a=cx+(row[k]-27.5)*sx*c+front
   local b=cx+(row[k+1]-27.5)*sx*c+front
   rect(math.min(a,b),yy,math.abs(b-a),sy,shade,math.min(255,shade+5),math.min(255,shade+10))
  end
 end
 gpu.updateDisplay(id)
end
while true do
 local now=os.epoch("utc")
 local dt=math.max(.05,math.min(.25,(now-last)/1000)); last=now
 t=(t+dt*math.pi/6)%(2*math.pi)
 local ok,err=pcall(frame)
 if not ok then
  print("Render: "..tostring(err))
  local valid,v=pcall(gpu.getDisplayInfo,id)
  if not valid or not v then sleep(2); os.reboot() end
  sleep(.5)
 else sleep(.05) end
end
