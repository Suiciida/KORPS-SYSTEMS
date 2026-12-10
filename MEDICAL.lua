local g=assert(peripheral.wrap("left"),"GPU ausente")
local m=assert(peripheral.wrap("back"),"Monitor ausente")
local layouts={{[11]=true,[13]=true,[15]=true},{[5]=true,[10]=true,[15]=true},{[1]=true,[3]=true,[5]=true}}
local active={}
local page,count=1,0
local colorsRGB={{23,100,206},{21,147,76},{120,59,195}}
local function remove(k)
 if active[k] then g.removeDisplay(active[k].id); active[k]=nil end
end
for _,id in ipairs(g.listDisplays()) do
 local i=g.getDisplayInfo(id)
 if i.x==137 and i.y>=42 and i.y+i.height<=45 and i.z>=559 and i.z+i.width<=564 and i.facing=="east" then g.removeDisplay(id) end
end
m.setTextScale(0.5)
local function draw()
 local buttons=layouts[page]
 local wanted={}
 for row=0,2 do
  local col=0
  while col<5 do
   if buttons[row*5+col+1] then col=col+1 else
    local start=col
    repeat col=col+1 until col==5 or buttons[row*5+col+1]
    local key=row..":"..start..":"..(col-start)
    wanted[key]={row=row,col=start,w=col-start}
   end
  end
 end
 local obsolete={}
 for k in pairs(active) do if not wanted[k] then obsolete[#obsolete+1]=k end end
 for _,k in ipairs(obsolete) do remove(k) end
 local w,h=m.getSize()
 m.setBackgroundColor(colors.black); m.setTextColor(colors.white); m.clear()
 for b in pairs(buttons) do
  local col=(b-1)%5; local row=math.floor((b-1)/5)
  local x1=math.floor(col*w/5)+1; local x2=math.floor((col+1)*w/5)
  local y1=math.floor(row*h/3)+1; local y2=math.floor((row+1)*h/3)
  m.setBackgroundColor(colors.green)
  for y=y1,y2 do m.setCursorPos(x1,y); m.write(string.rep(" ",x2-x1+1)) end
  local label="TOQUE"
  m.setCursorPos(x1+math.max(0,math.floor((x2-x1+1-#label)/2)),math.floor((y1+y2)/2)); m.write(label)
 end
 for k,v in pairs(wanted) do
  if not active[k] then
   local id=g.createDisplayAt(137,44-v.row,559+v.col,"east",v.w,1)
   assert(type(id)=="number","Falha ao criar display "..k)
   active[k]={id=id}
  end
  local id=active[k].id
  g.clear(id,table.unpack(colorsRGB[page]))
  local info=g.getDisplayInfo(id)
  g.drawText(id,"KORPS / "..count,4,4,255,255,255,"DejaVu Sans",12,"plain")
  g.updateDisplay(id)
 end
end
local ok,err=pcall(function()
 draw()
 while true do
  local _,side,x,y=os.pullEvent("monitor_touch")
  if side=="back" then
   local w,h=m.getSize()
   local col=math.min(4,math.floor((x-1)*5/w))
   local row=math.min(2,math.floor((y-1)*3/h))
   if layouts[page][row*5+col+1] then count=count+1; page=page%#layouts+1; draw() end
  end
 end
end)
if not ok then print(err) end
for k,v in pairs(active) do pcall(g.removeDisplay,v.id) end
