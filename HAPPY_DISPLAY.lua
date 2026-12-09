local gpu=assert(peripheral.find("cce_gpu"),"GPU CCExpanded nao encontrada")
local W,H,S
local function initGPU()
 for i=1,30 do
 gpu.refreshSize()
 sleep(.2)
 local w,h=gpu.getSize()
 if type(w)=="number" and type(h)=="number" and w>=48 and h>=48 then
 gpu.setSize(64)
 sleep(.2)
 gpu.refreshSize()
 W,H=gpu.getSize()
 if W>=48 and H>=48 then
 S=math.min(W,H)/180
 gpu.setBrightness(15)
 return
 end
 end
 end
 error("GPU sem monitor valido: confira a conexao 3x3")
end
initGPU()
local floor,abs,sin,cos,sqrt=math.floor,math.abs,math.sin,math.cos,math.sqrt
local function clamp(x,a,b) return math.max(a,math.min(b,x)) end
-- Each expression is a collection of matching vector paths.
-- Coordinates are normalized to the face, not the monitor.
local function path(points,r) return {points=points,r=r or 3} end
local function curve(a,b,c,d,r)
 local p={}
 for i=0,16 do local t=i/16;local u=1-t
 p[#p+1]={u^3*a[1]+3*u*u*t*b[1]+3*u*t*t*c[1]+t^3*d[1],u^3*a[2]+3*u*u*t*b[2]+3*u*t*t*c[2]+t^3*d[2]} end
 return path(p,r)
end
local function oval(x,y,rx,ry,r)
 local p={} for i=0,32 do local a=i*math.pi/16;p[#p+1]={x+rx*cos(a),y+ry*sin(a)} end
 return path(p,r)
end
local function line(x,y,X,Y,r) return path({{x,y},{X,Y}},r) end
local function eye(x,kind)
 if kind=="arc" then return curve({x-10,-23},{x-5,-39},{x+5,-39},{x+10,-23},3) end
 if kind=="closed" then return curve({x-10,-29},{x-4,-20},{x+5,-20},{x+10,-29},3) end
 if kind=="flat" then return line(x-10,-27,x+10,-27,3) end
 if kind=="wink" then return path({{x+9,-36},{x-8,-27},{x+9,-20}},3) end
 if kind=="wide" then return oval(x,-27,8,13,2.5) end
 if kind=="heart" then return path({{x,-17},{x-11,-29},{x-10,-36},{x-5,-39},{x,-34},{x+5,-39},{x+10,-36},{x+11,-29},{x,-17}},3) end
 if kind=="spiral" then local p={} for i=0,64 do local a=i*.22;local r=i*.15;p[#p+1]={x+cos(a)*r,-27+sin(a)*r} end return path(p,2) end
 if kind=="cross" then return path({{x-8,-35},{x+8,-19},{x,-27},{x+8,-35},{x-8,-19}},3) end
 if kind=="angry" then local s=x<0 and 1 or -1;return line(x-6*s,-35,x+6*s,-23,5) end
 return line(x,-34,x+1,-23,5)
end
local function mouth(kind)
 if kind=="tongue" then return path({{-30,4},{-24,13},{-17,20},{-9,25},{0,27},{7,26},{7,38},{10,43},{15,44},{20,40},{22,32},{22,19},{26,12},{30,3}},3) end
 if kind=="open" or kind=="laugh" then
 local p=curve({-31,4},{-17,40},{20,40},{31,3},3)
 local q=curve({31,3},{12,11},{-12,11},{-31,4},3)
 for i=2,#q.points do p.points[#p.points+1]=q.points[i] end
 return p
 end
 if kind=="o" then return oval(0,19,9,14,3) end
 if kind=="yawn" then return oval(0,19,14,19,3) end
 if kind=="sad" then return curve({-23,25},{-13,4},{14,4},{23,25},3) end
 if kind=="flat" then return line(-22,18,22,17,3) end
 if kind=="smirk" then return curve({-29,16},{-7,33},{20,23},{30,0},3) end
 if kind=="wave" then return path({{-27,20},{-18,11},{-9,22},{0,12},{9,22},{18,11},{27,20}},3) end
 if kind=="tiny" then return curve({-12,13},{-5,24},{6,24},{12,12},3) end
 if kind=="grit" then return path({{-25,10},{25,10},{25,26},{-25,26},{-25,10}},3) end
 return curve({-31,4},{-19,37},{19,39},{31,1},3.5)
end
local specs={
 {"happy","normal","normal","smile",30},
 {"delighted","arc","arc","open",15},
 {"laugh","arc","arc","laugh",8},
 {"wink","normal","wink","smirk",7},
 {"bored","flat","flat","flat",4},
 {"annoyed","angry","angry","flat",3},
 {"angry","angry","angry","sad",2},
 {"suspicious","flat","normal","smirk",4},
 {"surprised","wide","wide","o",3},
 {"scared","wide","wide","grit",1},
 {"confused","normal","wide","wave",3},
 {"shy","arc","arc","tiny",3},
 {"love","heart","heart","smile",2},
 {"sleepy","closed","closed","yawn",3},
 {"sad","normal","normal","sad",2},
 {"mischief","normal","flat","smirk",4},
 {"guffaw","arc","arc","laugh",3},
 {"uneasy","wink","wink","wave",1},
 {"content","closed","closed","tiny",4},
 {"dizzy","spiral","spiral","o",2},
 {"angryTongue","angry","angry","tongue",2},
 {"playfulTongue","normal","wink","tongue",4},
 {"sillyTongue","arc","arc","tongue",3},
 {"panic","wide","wide","yawn",1},
 {"nausea","cross","cross","wave",1},
 {"crying","closed","closed","sad",1},
 {"peace","flat","wink","tongue",1}
}
local function resample(p,n)
 local lengths={0};local total=0
 for i=2,#p.points do local a,b=p.points[i-1],p.points[i];total=total+sqrt((a[1]-b[1])^2+(a[2]-b[2])^2);lengths[i]=total end
 local out={};local j=2
 for i=0,n-1 do local d=total*i/(n-1)
 while j<#lengths and lengths[j]<d do j=j+1 end
 local a,b=p.points[j-1],p.points[j];local f=(d-lengths[j-1])/math.max(.0001,lengths[j]-lengths[j-1])
 out[#out+1]={a[1]+(b[1]-a[1])*f,a[2]+(b[2]-a[2])*f} end
 return {points=out,r=p.r}
end
local faces={};local weight=0
for i,v in ipairs(specs) do
 faces[i]={resample(eye(-27,v[2]),24),resample(eye(27,v[3]),24),resample(mouth(v[4]),48)}
 weight=weight+v[5]
end
-- Scanline rasterizer: merge overlapping white spans before GPU calls.
local rows={}
local function disk(x,y,r)
 for yy=math.max(1,math.ceil(y-r)),math.min(H,floor(y+r)) do
 local dx=sqrt(math.max(0,r*r-(yy-y)^2))
 local l,h=math.max(1,math.ceil(x-dx)),math.min(W,floor(x+dx))
 if l<=h then local row=rows[yy] or {};rows[yy]=row;row[#row+1]={l,h} end
 end
end
local function segment(x,y,X,Y,r)
 local n=math.max(1,math.ceil(math.max(abs(X-x),abs(Y-y))/math.max(1,r*.65)))
 for i=0,n do local f=i/n;disk(x+(X-x)*f,y+(Y-y)*f,r) end
end
local function flush()
 gpu.fill(0,0,0)
 for y,row in pairs(rows) do
 table.sort(row,function(a,b)return a[1]<b[1] end)
 local l,h=row[1][1],row[1][2]
 for i=2,#row do local a,b=row[i][1],row[i][2]
 if a<=h+1 then h=math.max(h,b) else gpu.filledRectangle(l,y,h-l+1,1,255,255,255);l,h=a,b end end
 gpu.filledRectangle(l,y,h-l+1,1,255,255,255)
 end
 gpu.sync();rows={}
end
local function mix(a,b,f)return a+(b-a)*f end
local function blend(a,b,f)
 local out={}
 for k=1,3 do local p={points={},r=mix(a[k].r,b[k].r,f)}
 for j,v in ipairs(a[k].points) do local q=b[k].points[j];p.points[j]={mix(v[1],q[1],f),mix(v[2],q[2],f)} end
 out[k]=p end
 return out
end
local function choose()
 local r=math.random()*weight
 for i,v in ipairs(specs) do r=r-v[5];if r<=0 then return i end end
 return 1
end
local mood=1;local from=faces[1];local current=from
local change=-1;local nextMood=20+math.random()*25;local nextLook=4;local nextBlink=3
local x,y,tx,ty=0,0,0,0
local start=os.clock();local last=start
local names={"Feliz","Muito feliz","Rindo","Piscadela","Entediado","Irritado","Bravo","Desconfiado","Surpreso","Assustado","Confuso","Envergonhado","Apaixonado","Sonolento","Triste","Travesso","Gargalhando","Desconfortavel","Satisfeito","Tontura","Bravo com lingua","Debochado com lingua","Brincalhao com lingua","Panico","Enjoado","Chorando","Paz e deboche"}
local fixed=false
local resetGPU=false
local selected=1
local function menu()
 local w,h=term.getSize()
 term.setBackgroundColor(colors.black);term.setTextColor(colors.white);term.clear()
 local function put(y,s,col)
 if y<=h then term.setCursorPos(1,y);term.setTextColor(col or colors.white);term.write(s:sub(1,w)) end
 end
 put(1,"HAPPY DISPLAY / CONTROL")
 put(2,fixed and "MODO: FIXO" or "MODO: AUTOMATICO",colors.lime)
 put(3,"Atual: "..names[mood].." | "..W.."x"..H)
 local count=math.max(1,h-6)
 local first=math.max(1,math.min(selected-math.floor(count/2),#names-count+1))
 for i=first,math.min(#names,first+count-1) do
 put(4+i-first,string.format("%s %02d %s",i==selected and ">" or " ",i,names[i]),i==selected and colors.yellow or colors.white)
 end
 put(h-2,"W/S ou setas: navegar")
 put(h-1,"ENTER: fixar | A: automatico")
 put(h,"R: GPU | HOME/END: inicio/fim")
end
local function switch(i,t)
 from=current;mood=i;change=t
 nextBlink=t+3+math.random()*4
end
local function controls()
 menu()
 while true do
 local _,key=os.pullEvent("key")
 if key==keys.up or key==keys.w then selected=(selected-2)%#names+1
 elseif key==keys.down or key==keys.s then selected=selected%#names+1
 elseif key==keys.home then selected=1
 elseif key==keys["end"] then selected=#names
 elseif key==keys.enter or key==keys.numPadEnter then
 fixed=true;switch(selected,os.clock()-start)
 elseif key==keys.r then resetGPU=true
 elseif key==keys.a then
 fixed=false;local t=os.clock()-start;switch(1,t);nextMood=t+20+math.random()*25
 end
 menu()
 end
end
local function animate()
 while true do
 if resetGPU then resetGPU=false;initGPU();rows={};menu() end
 local now=os.clock();local t=now-start;local dt=clamp(now-last,.01,.25);last=now
 if not fixed and t>=nextMood then
 if mood==1 then
 local i=choose();if i==1 then i=2 end
 switch(i,t);nextMood=t+2+math.random()*3
 else
 switch(1,t);nextMood=t+20+math.random()*25
 end
 menu()
 end
 local f=clamp((t-change)/.45,0,1);f=f*f*(3-2*f)
 current=blend(from,faces[mood],f)
 if t>=nextLook then
 if tx~=0 or ty~=0 then tx,ty=0,0;nextLook=t+5+math.random()*9
 else tx=math.random(-16,16);ty=math.random(-6,6);nextLook=t+2+math.random()*3 end
 end
 if t>nextBlink+.2 then nextBlink=t+4+math.random()*5 end
 local blink=clamp(1-abs(t-nextBlink)/.16,0,1)
 local a=1-math.exp(-dt*6);x=mix(x,tx,a);y=mix(y,ty,a)
 local laugh=(mood==3 or mood==17) and f or 0
 local angle=x*.003+sin(t*.65)*.012+(mood==20 and sin(t*5)*.18*f or 0)
 local sx=1+laugh*.045*sin(t*15);local sy=1-laugh*.045*sin(t*15)
 local cx=W/2+(x-(mood==27 and 13*f or 0))*S;local cy=H/2+(y+sin(t*1.1)*.7+laugh*sin(t*15)*3)*S
 for k,p in ipairs(current) do
 local px,py
 for _,v in ipairs(p.points) do
 local X,Y=v[1],v[2]
 if k<=2 then
 if mood==20 then local ex=k==1 and -27 or 27;local dx,dy=X-ex,Y+27;local spin=t*4;X=ex+dx*cos(spin)-dy*sin(spin);Y=-27+dx*sin(spin)+dy*cos(spin) end
 local kind=specs[mood][k+1]
 if f>=.99 and (kind=="normal" or kind=="wide" or kind=="angry") and mood~=4 and mood~=22 then Y=-27+(Y+27)*(1-blink*.94) end
 X=X+x*.12 end
 if k==3 and ((mood>=21 and mood<=23) or mood==27) and Y>25 then X=X+sin(t*8)*(Y-25)*.18;Y=Y+sin(t*5)*(Y-25)*.12 end
 if k==3 then Y=Y+laugh*sin(t*13)*math.max(0,Y-3)*.13 end
 X,Y=X*sx,Y*sy
 local xx=cx+(X*cos(angle)-Y*sin(angle))*S
 local yy=cy+(X*sin(angle)+Y*cos(angle))*S
 if px then segment(px,py,xx,yy,math.max(1,p.r*S)) else disk(xx,yy,math.max(1,p.r*S)) end
 px,py=xx,yy
 end
 end
 if mood==26 then for _,ex in ipairs({-27,27}) do local xx=cx+ex*S;local yy=cy-14*S;local d=(t*20)%35;segment(xx,yy,xx,yy+(12+d)*S,2*S) end end
 if mood==27 then
 local a=f
 local hx=cx+55*S;local hy=cy+(12+sin(t*3)*3+35*(1-a))*S
 local ang=.15+sin(t*3)*.12
 local function point(x,y) return hx+(x*cos(ang)-y*sin(ang))*S,hy+(x*sin(ang)+y*cos(ang))*S end
 local function handline(x,y,X,Y,r)
 local u,v=point(x,y);local U,V=point(X,Y);segment(u,v,U,V,r*S*a)
 end
 if a>.1 then
 handline(0,10,-8,-17,4)
 handline(5,10,13,-21,4)
 handline(-5,10,-11,4,3)
 handline(-6,12,-4,23,7)
 handline(2,12,4,23,8)
 handline(10,12,10,21,5)
 handline(0,23,0,29,6)
 end
 end
 flush();sleep(.05)
end

end
parallel.waitForAny(animate,controls)
