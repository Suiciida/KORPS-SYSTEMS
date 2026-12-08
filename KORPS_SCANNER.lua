local out={}
local seen={}
local faces={north=true,south=true,east=true,west=true}
for y=39,51 do
  local blocks=commands.getBlockInfos(77,y,619,105,y,656)
  for _,b in ipairs(blocks) do
    if b.name=='computercraft:monitor_advanced' or b.name=='computercraft:monitor_normal' then
      local n=b.nbt or {}
      if n.x and n.y and n.z and n.Width==1 and n.Height==1 then
        local f=(b.state or {}).facing
        local k=n.x..','..n.y..','..n.z
        if faces[f] and not seen[k] then
          seen[k]=true
          out[#out+1]={x=n.x,y=n.y,z=n.z,facing=f,width=1,height=1}
        end
      end
    end
  end
  print('Scanning Y='..y..' | Found: '..#out)
  sleep(0)
end
table.sort(out,function(a,b) if a.facing~=b.facing then return a.facing<b.facing end if a.x~=b.x then return a.x<b.x end if a.z~=b.z then return a.z<b.z end return a.y<b.y end)
local f=assert(fs.open('korps_scan.db','w'))
f.write(textutils.serialize(out)); f.close()
print('SCAN COMPLETE: '..#out)
for i,b in ipairs(out) do print(i,b.x,b.y,b.z,b.facing) end
print('Saved: korps_scan.db')
