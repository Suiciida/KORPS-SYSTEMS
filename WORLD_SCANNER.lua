local a={...}
if not commands then print("Use Command Computer") return end
local target=a[1] or "mekanism:creative_fluid_tank"
local x1,z1,x2,z2=tonumber(a[2]),tonumber(a[3]),tonumber(a[4]),tonumber(a[5])
if not x1 or not z1 or not x2 or not z2 then print("worldscan ID X1 Z1 X2 Z2 [Ymin Ymax]") return end
local lo,hi=tonumber(a[6]) or -64,tonumber(a[7]) or 319
if lo>hi or lo< -64 or hi>319 then print("Altura invalida") return end
local xmin,xmax=math.floor(math.min(x1,x2)/16),math.floor(math.max(x1,x2)/16)
local zmin,zmax=math.floor(math.min(z1,z2)/16),math.floor(math.max(z1,z2)/16)
local total=(xmax-xmin+1)*(zmax-zmin+1)
local signature=table.concat({target,xmin,zmin,xmax,zmax,lo,hi}," ")
local nextIndex=0
if fs.exists("worldscan.state") then
 local f=fs.open("worldscan.state","r")
 if f.readLine()==signature then nextIndex=tonumber(f.readLine()) or 0 end
 f.close()
end
if nextIndex==0 then local f=fs.open("worldscan.txt","w") f.writeLine(signature) f.close() end
local found,skipped,errors=0,0,0
for index=nextIndex,total-1 do
 local x=(xmin+math.floor(index/(zmax-zmin+1)))*16
 local z=(zmin+index%(zmax-zmin+1))*16
 local ok,loaded=pcall(commands.exec,"execute if loaded "..x.." "..lo.." "..z)
 if ok and loaded then
  for y=lo,hi,16 do
   local ey=math.min(y+15,hi)
   local success,b=pcall(commands.getBlockInfos,x,y,z,x+15,ey,z+15)
   if success and type(b)=="table" and #b==256*(ey-y+1) then
    local i=0
    for by=y,ey do for bz=z,z+15 do for bx=x,x+15 do
     i=i+1
     if b[i].name==target then
      local v,info=pcall(commands.getBlockInfo,bx,by,bz)
      if v and info.name==target then
       local pos=bx.." "..by.." "..bz
       found=found+1
       print("ACHADO: "..pos)
       local f=fs.open("worldscan.txt","a") f.writeLine(pos) f.close()
      else errors=errors+1 end
     end
    end end end
   else errors=errors+1 end
   sleep(0.1)
  end
 else skipped=skipped+1 end
 local f=fs.open("worldscan.state","w") f.writeLine(signature) f.writeLine(tostring(index+1)) f.close()
 if index%20==0 then print(index+1 .. "/" ..total.." | Achados "..found.." | Pulados "..skipped) end
 sleep(0.05)
end
print("Fim. Achados nesta execucao: "..found)
print("Chunks pulados: "..skipped.." | Erros: "..errors)
print("Veja worldscan.txt. Para repetir: delete worldscan.state")
