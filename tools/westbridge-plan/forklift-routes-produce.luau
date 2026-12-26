--!strict
-- (produce: the same search as forklift-routes.luau, with this building's coordinates; planning only)
-- Academy forklift routes, from the builder's numbers (Academy.luau, CPKit.luau). Hybrid search.
local process = require("@lune/process")
local REAR, MAST, FORK, LOAD, W, PIV = 5.55, 1.82, 5.30, 5.85, 3.9, 0.9
type R = {number}
local function rects(names: {string}): {R}
  local all: {[string]: {R}} = {
    shell = {{-560,-440,-550,-543},{-453,-440,-550,-460},{-560,-551,-550,-460},{-560,-490,-490,-460},{-560,-440,-475,-460}},
    docks = {{-690.5,-681.5,-781,-775},{-676.5,-667.5,-781,-775}},
    s1={{-464,-460,-540.1,-536.7}}, s2={{-464,-460,-535.3,-531.9}}, s3={{-464,-460,-527.1,-523.7}}, s4={{-464,-460,-522.3,-518.9}}, fp={{-465.8,-454.2,-518.45,-514.55}},
    racks = {{-544,-481,-543,-539},{-544,-481,-523.4,-515.4},{-544,-481,-499.8,-495.8},{-479,-467,-498.2,-489.9}},
    rails = {{-667.35,-667.05,-830.65,-808.85},{-660.95,-660.65,-825.65,-805},{-661.35,-661.05,-805.15,-781.25}},
    drop = {{-667.05,-661.35,-831.5,-805}}, -- the ramp itself, closed off
    wells = {{-661.05,-640,-831.5,-781}}, -- the van bay, closed off
    staged = {{-464,-460,-540.1,-536.7},{-464,-460,-535.3,-531.9},{-464,-460,-527.1,-523.7},{-464,-460,-522.3,-518.9}}, jackP = {{-460.6,-453.9,-531,-528}}, stack={{-478,-474,-542.8,-538.8}},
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
  local function key(x,z,t) return (math.floor((x+560)/0.3)*400 + math.floor((z+552)/0.3))*72 + math.floor((t%(2*math.pi))/math.rad(5)+0.5)%72 end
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
  for _, m in {1.0,0.5,0.3,0.15,0.0} do
    local ok, ch = search(obs, s, goal, m, loaded)
    if ok then top = m; print(string.format("%-62s OK with %.2f to spare, %d changes of direction", name, m, ch)); break end
  end
  if not top then print(string.format("%-62s DOES NOT FIT", name)) end
end
local function near(gx,gz,gt,tol,ta) return function(x,z,t) local d=math.abs((t-gt+180)%360-180); return math.abs(x-gx)<=tol and math.abs(z-gz)<=tol and d<=ta end end
local function rackN(gx) return function(x,z,t) return math.abs(x-gx)<=0.35 and math.abs((t-270+180)%360-180)<=2.6 and z<=-539+LOAD+0.8 end end
local function rack2S(gx) return function(x,z,t) return math.abs(x-gx)<=0.35 and math.abs((t-270+180)%360-180)<=2.6 and z<=-515.4+LOAD+0.8 end end
local base: {string} = {"shell","racks","jackP","stack","fp"}
local function w(t) local o = table.clone(base) for _, n in t do table.insert(o, n) end return o end
best("A: dock 1 north pallet -> aisle 1 rack", w{"s2","s3","s4"}, {-465.9,-538.4,0}, rackN(-500), true)
best("A: dock 1 south pallet -> aisle 1 rack", w{"s1","s3","s4"}, {-465.9,-533.6,0}, rackN(-500), true)
best("A: dock 2 north pallet -> aisle 1 rack", w{"s1","s2","s4"}, {-465.9,-525.4,0}, rackN(-500), true)
best("A: dock 2 south pallet -> aisle 1 rack", w{"s1","s2","s3"}, {-465.9,-520.6,0}, rackN(-500), true)
best("B: aisle 2 rack -> dock 3 north place", w{}, {-465.9,-512.4,0}, rack2S(-500), true)
best("B: aisle 2 rack -> dock 3 south place", w{}, {-465.9,-507.6,0}, rack2S(-500), true)
best("B: aisle 2 rack -> dock 4 north place", w{}, {-465.9,-499.4,0}, rack2S(-500), true)
best("B: aisle 2 rack -> dock 4 south place", w{}, {-465.9,-494.6,0}, rack2S(-500), true)
-- (the parked forklift set aside, as it is on the screen of a player working here)
base = {"shell","racks","jackP","stack"}
best("no parked one: dock 2 south pallet -> aisle 1 rack", w{"s1","s2","s3"}, {-465.9,-520.6,0}, rackN(-500), true)
best("no parked one: dock 2 south pallet -> aisle 2 rack", w{"s1","s2","s3"}, {-465.9,-520.6,0}, rack2S(-500), true)
best("no parked one: aisle 2 rack -> dock 3 north place", w{}, {-465.9,-512.4,0}, rack2S(-500), true)
best("aisle 2: far west place -542", w{}, {-465.9,-507.6,0}, rack2S(-541), true)
