local a={...}
if not commands then print("Use um Command Computer.") return end
local target=a[1] or "mekanism:creative_fluid_tank"
local r=tonumber(a[2]) or 100
local lo=tonumber(a[3]) or -64
local hi=tonumber(a[4]) or 319
if r<0 or r>500 or lo>hi or lo< -64 or hi>319 or r%1~=0 or lo%1~=0 or hi%1~=0 then print("Parametros invalidos.") return end
local cx,cy,cz=commands.getBlockPosition()
local n,failed,scanned=0,0,0
local f=assert(fs.open("resultados.txt","w"))
f.writeLine(target)
f.close()
print("KORPS | BLOCK SCANNER")
print(target)
for x=cx-r,cx+r,16 do
 for z=cz-r,cz+r,16 do
  for y=lo,hi,16 do
   local ex,ey,ez=math.min(x+15,cx+r),math.min(y+15,hi),math.min(z+15,cz+r)
   local ok,b=pcall(commands.getBlockInfos,x,y,z,ex,ey,ez)
   if ok and type(b)=="table" and #b==(ex-x+1)*(ey-y+1)*(ez-z+1) then
    local i=0
    for by=y,ey do
     for bz=z,ez do
      for bx=x,ex do
       i=i+1
       if b[i].name==target then
        local valid,info=pcall(commands.getBlockInfo,bx,by,bz)
        if valid and info.name==target then
         n=n+1
         local pos=bx.." "..by.." "..bz
         print("ENCONTRADO: "..pos)
         local out=assert(fs.open("resultados.txt","a"))
         out.writeLine(pos)
         out.close()
        else failed=failed+1 end
       end
      end
     end
    end
    scanned=scanned+#b
   else failed=failed+1 end
   sleep(0.1)
  end
 end
 print("X: "..x.." | Achados: "..n)
end
print("FIM | Achados: "..n)
print("Blocos lidos: "..scanned)
print("Falhas: "..failed)
print("Veja resultados.txt")
