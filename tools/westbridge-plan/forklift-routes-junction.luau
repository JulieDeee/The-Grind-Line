--!strict
-- (junction: the same search as forklift-routes.luau, with this building's coordinates; planning only)
-- Academy forklift routes, from the builder's numbers (Academy.luau, CPKit.luau). Hybrid search.
local process = require("@lune/process")
local REAR, MAST, FORK, LOAD, W, PIV = 5.55, 1.82, 5.30, 5.85, 3.9, 0.9
type R = {number}
local function rects(names: {string}): {R}
  local all: {[string]: {R}} = {
    shell = {{-300,-291,-870,-795},{-300,-240,-870,-859},{-300,-240,-801,-795},{-249.3,-240,-860,-834},{-260.9,-240,-828.5,-800},{-282.7,-258,-804.2,-801},{-291,-282.7,-805.8,-801}},
    docks = {{-690.5,-681.5,-781,-775},{-676.5,-667.5,-781,-775}},
    racks = {{-271.2,-252.8,-858.4,-854.2},{-271.2,-252.8,-838.2,-834}}, ind={{-271,-249.4,-834,-827.5}}, jk={{-291,-285,-847.5,-845.5},{-291,-285,-818.5,-816.5}}, r1={{-265.2,-261.2,-821.2,-817.8}}, o3={{-265.2,-261.2,-826.7,-823.3}}, o4={{-265.2,-261.2,-815.7,-812.3}}, fp={{-272.0,-260.9,-810.9,-806.9}},
    rails = {{-667.35,-667.05,-830.65,-808.85},{-660.95,-660.65,-825.65,-805},{-661.35,-661.05,-805.15,-781.25}},
    drop = {{-667.05,-661.35,-831.5,-805}}, -- the ramp itself, closed off
    wells = {{-661.05,-640,-831.5,-781}}, -- the van bay, closed off
    staged = {{-690.1,-686.7,-791.4,-787.4},{-685.3,-681.9,-791.4,-787.4},{-676.1,-672.7,-791.4,-787.4},{-671.3,-667.9,-791.4,-787.4}},
    charger = {{-680.2,-677.8,-781.8,-781}},
    fl2 = {{-689.5,-677.1,-825.5,-821.5}}, -- the forklift shown working, with its load
    fl1 = {{-680.95,-677.05,-793.25,-782.4}}, -- the parked one
    walk = {{-649.6,-648,-831.5,-786},{-661,-648,-831.5,-829.8}}, -- the green walks in the van bay
    cones = {{-658,-657,-813.5,-812.5},{-652,-651,-818,-817},{-658,-657,-822.5,-821.5},{-652,-651,-827,-826}},
    pracpallet = {{-655.9,-652.5,-813.9,-809.9}},
    jack = {{-654.2,-651.8,-804.2,-798}},
  }
  local out = {}
  for _, n in names do for _, r in all[n] do table.insert(out, r) end end
  return out
end
local function clear(obs: {R}, x: number, z: number, th: number, m: number, loaded: boolean): boolean
  local ux, uz = math.cos(th), math.sin(th)
  local parts = {{-REAR, MAST, W/2}, {MAST, if loaded then LOAD else FORK, if loaded then 1.7 else 1.0}}
  for _, p in parts do
    local a, b, hw = p[1]-m, p[2]+m, p[3]+m
    local cx, cz, hl = x+ux*(a+b)/2, z+uz*(a+b)/2, (b-a)/2
    local ex, ez = math.abs(ux)*hl+math.abs(uz)*hw, math.abs(uz)*hl+math.abs(ux)*hw
    for _, r in obs do
      local rx, rz, hx, hz = (r[1]+r[2])/2, (r[3]+r[4])/2, (r[2]-r[1])/2, (r[4]-r[3])/2
      local dx, dz = rx-cx, rz-cz
      if math.abs(dx) < ex+hx and math.abs(dz) < ez+hz
        and math.abs(dx*ux+dz*uz) < hl+math.abs(ux)*hx+math.abs(uz)*hz
        and math.abs(-dx*uz+dz*ux) < hw+math.abs(uz)*hx+math.abs(ux)*hz then return false end
    end
  end
  return true
end
local function search(obs, s: R, goal: (number,number,number)->boolean, m, loaded): (boolean, number, number)
  if not clear(obs, s[1], s[2], math.rad(s[3]), m, loaded) then return false, -1, 0 end
  local seen: {[number]: boolean} = {}
  local function key(x,z,t) return (math.floor((x+300)/0.3)*400 + math.floor((z+866)/0.3))*72 + math.floor((t%(2*math.pi))/math.rad(5)+0.5)%72 end
  local q = {{s[1], s[2], math.rad(s[3]), 0, 0}}; seen[key(s[1],s[2],math.rad(s[3]))]=true
  local i = 1
  -- by fewest changes of direction: a two-level queue
  local nextq = {}
  local changes = 0
  while true do
    while i <= #q do
      local c = q[i]; i += 1
      local x, z, th, g = c[1], c[2], c[3], c[4]
      if goal(x, z, math.deg(th)%360) then return true, changes, i end
      for _, dir in {1,-1} do
        for _, lock in {0, 1, -1, 0.35, -0.35} do
          local nx, nz, nt = x, z, th
          local ok = true
          if lock == 0 then
            nx += math.cos(th)*0.4*dir; nz += math.sin(th)*0.4*dir
          else
            local rad = PIV/math.abs(lock)
            if math.abs(lock) < 1 then rad = 5 end
            local sg = math.sign(lock)
            local da = math.rad(5)
            local px, pz = x - math.sin(th)*sg*rad, z + math.cos(th)*sg*rad
            nt = th + sg*dir*da
            nx, nz = px + math.sin(nt)*sg*rad, pz - math.cos(nt)*sg*rad
          end
          ok = clear(obs, nx, nz, nt, m, loaded)
          if ok then
            local k = key(nx,nz,nt)
            if not seen[k] then
              local node = {nx,nz,nt,dir,0}
              if g ~= 0 and g ~= dir then table.insert(nextq, node) else seen[k]=true; table.insert(q, node) end
            end
          end
        end
      end
    end
    if #nextq == 0 then return false, changes, i end
    changes += 1; q = {}; i = 1
    for _, n in nextq do local k = key(n[1],n[2],n[3]); if not seen[k] then seen[k]=true; table.insert(q,n) end end
    nextq = {}
  end
end
local function best(name, obsNames, s, goal, loaded)
  local obs = rects(obsNames)
  local top = nil
  for _, m in {1.0,0.75,0.5,0.3,0.15,0.0} do
    local ok, ch = search(obs, s, goal, m, loaded)
    if ok then top = m; print(string.format("%-62s OK with %.2f to spare, %d changes of direction", name, m, ch)); break end
  end
  if not top then print(string.format("%-62s DOES NOT FIT", name)) end
end
local function near(gx,gz,gt,tol,ta) return function(x,z,t) local d=math.abs((t-gt+180)%360-180); return math.abs(x-gx)<=tol and math.abs(z-gz)<=tol and d<=ta end end
local base = {"shell","racks","ind","jk"}
local function w(t) local o = table.clone(base) for _, n in t do table.insert(o, n) end return o end
local function sq(gx,gz,gt) return function(x,z,t) return math.abs(x-gx)<=0.35 and math.abs(z-gz)<=0.35 and math.abs((t-gt+180)%360-180)<=2.6 end end
local function rk(gx, n) local g = if n then 270 else 90 return function(x,z,t) return math.abs(x-gx)<=0.35 and math.abs((t-g+180)%360-180)<=2.6 and (if n then z<=-854.2+LOAD+0.8 else z>=-838.2-LOAD-0.8) end end
best("Junction: bay -> dock aisle, facing north", w{"r1","o3","o4"}, {-266.3,-808.9,0}, function(x,z,t) return z<-830 and math.abs((t-270+180)%360-180)<=6 end, false)
for _, x in {-268.5,-264.5,-259.5,-255.5} do
  best("Junction: receiving's pallet -> rack N, x "..x, w{"o3","o4","fp"}, {-267.1,-819.5,0}, rk(x,true), true)
  best("Junction: receiving's pallet -> rack S, x "..x, w{"o3","o4","fp"}, {-267.1,-819.5,0}, rk(x,false), true)
end
best("Junction: rack N -> outbound 3's front place", w{"r1","o3","o4","fp"}, {-272,-825,0}, rk(-264.5,true), true)
best("Junction: rack N -> outbound 4's front place", w{"r1","o3","o4","fp"}, {-272,-814,0}, rk(-264.5,true), true)
best("Junction: bay (0.8 back) -> dock aisle, facing north", w{"r1","o3","o4"}, {-267.1,-808.4,0}, function(x,z,t) return z<-830 and math.abs((t-270+180)%360-180)<=6 end, false)
best("Junction: rack N -> outbound 4, with 3 already set down", (function() local o=w{"r1","o3","o4","fp"}; return o end)(), {-272,-814,0}, rk(-259.5,true), true)
