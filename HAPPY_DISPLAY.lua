local gpu = peripheral.find('cce_gpu')
assert(gpu, 'GPU CCExpanded nao encontrada')
local RES = 64
local FRAME = 0.05
local function waitScreen()
  for i=1,30 do
    gpu.refreshSize(); sleep(0.2)
    local w,h = gpu.getSize()
    if w and h and w>=48 and h>=48 then return end
  end
  error('Conecte os monitores 3x3 a GPU')
end
waitScreen()
gpu.setSize(RES)
local W,H = gpu.getSize()
gpu.setBrightness(15)
local S = math.min(W,H)/200
local function rect(x,y,w,h)
  x,y=math.floor(x+0.5),math.floor(y+0.5)
  w,h=math.max(1,math.floor(w+0.5)),math.max(1,math.floor(h+0.5))
  if x<1 then w=w+x-1;x=1 end
  if y<1 then h=h+y-1;y=1 end
  w,h=math.min(w,W-x+1),math.min(h,H-y+1)
  if w>0 and h>0 then gpu.filledRectangle(x,y,w,h,255,255,255) end
end
local function ellipse(x,y,rx,ry)
  rx,ry=math.max(1,rx),math.max(1,ry)
  for yy=math.ceil(y-ry),math.floor(y+ry) do
    local r=rx*math.sqrt(math.max(0,1-((yy-y)/ry)^2))
    rect(x-r,yy,2*r+1,1)
  end
end
local function stroke(x1,y1,x2,y2,x3,y3,r)
  local n=math.max(8,math.ceil((math.abs(x3-x1)+math.abs(y2-y1)+math.abs(y3-y2))/math.max(1,r)))
  for i=0,n do
    local t=i/n;local u=1-t
    ellipse(u*u*x1+2*u*t*x2+t*t*x3,u*u*y1+2*u*t*y2+t*t*y3,r,r)
  end
end
local moods={{1,1,0},{1.35,.8,0},{-.65,.65,1},{.12,.3,0},{.8,1.25,0}}
local mood=1
local smile,eye,anger=1,1,0
local look,vertical,tx,ty=0,0,0,0
local nextMood,nextLook,nextBlink=8,1,2
local start=os.clock();local last=start
while true do
  local now=os.clock();local t=now-start;local dt=math.min(.2,math.max(.01,now-last));last=now
  if t>=nextMood then
    local r=math.random();mood=r<.62 and 1 or r<.77 and 2 or r<.86 and 3 or r<.94 and 4 or 5
    nextMood=t+(mood==3 and 2 or 4)+math.random()*4
  end
  if t>=nextLook then
    tx=math.random(-24,24);ty=math.random(-10,10)
    if math.random()<.35 then tx,ty=0,0 end
    nextLook=t+1.3+math.random()*3
  end
  if t>nextBlink+.22 then nextBlink=t+2+math.random()*4 end
  local blink=math.max(0,1-math.abs(t-nextBlink)/.18)
  local a=1-math.exp(-dt*7);local m=moods[mood]
  smile=smile+(m[1]-smile)*a;eye=eye+(m[2]-eye)*a;anger=anger+(m[3]-anger)*a
  look=look+(tx-look)*a;vertical=vertical+(ty-vertical)*a
  local cx=W/2+look*S;local cy=H/2+(vertical+math.sin(t*1.7)*2)*S
  gpu.fill(0,0,0)
  for _,side in ipairs({-1,1}) do
    local x=cx+side*30*S;local y=cy-25*S+side*look*.07*S
    local ry=math.max(1,13*S*eye*(1-blink))
    ellipse(x,y,5*S,ry)
    if anger>.15 then
      local by=y-19*S
      stroke(x-8*S,by-side*4*S*anger,x,by,x+8*S,by+side*4*S*anger,2*S)
    end
  end
  local mw=(43-anger*12)*S;local my=cy+12*S+anger*12*S
  stroke(cx-mw,my,cx,my+(48*smile+math.sin(t*3)*2)*S,cx+mw,my,3.6*S)
  gpu.sync()
  sleep(FRAME)
end
