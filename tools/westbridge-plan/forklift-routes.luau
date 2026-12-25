--!strict
-- Academy forklift routes, from the builder's numbers (Academy.luau, CPKit.luau). Hybrid search.
local process = require("@lune/process")
local REAR, MAST, FORK, LOAD, W, PIV = 5.55, 1.82, 5.30, 5.85, 3.9, 0.9
type R = {number}
local function rects(names: {string}): {R}
  local all: {[string]: {R}} = {
    shell = {{-700,-694,-840,-775},{-700,-640,-840,-831.5},{-648,-640,-840,-775},{-700,-690.5,-781,-775},{-681.5,-676.5,-781,-775},{-667.5,-640,-781,-775}},
    docks = {{-690.5,-681.5,-781,-775},{-676.5,-667.5,-781,-775}},
    racks = {{-694,-690,-830,-812},{-674.4,-670.4,-830,-812}},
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
  local function key(x,z,t) return (math.floor((x+700)/0.3)*400 + math.floor((z+840)/0.3))*72 + math.floor((t%(2*math.pi))/math.rad(5)+0.5)%72 end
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
  for _, m in {1.5,1.2,1.0,0.75,0.5,0.3,0.15,0.0} do
    local ok, ch = search(obs, s, goal, m, loaded)
    if ok then top = m; print(string.format("%-62s OK with %.2f to spare, %d changes of direction", name, m, ch)); break end
  end
  if not top then print(string.format("%-62s DOES NOT FIT", name)) end
end
local function near(gx,gz,gt,tol,ta) return function(x,z,t) local d=math.abs((t-gt+180)%360-180); return math.abs(x-gx)<=tol and math.abs(z-gz)<=tol and d<=ta end end
local DOCK = {"shell","docks","racks","rails","drop","wells","staged","charger"}
local DOCKfree = {"shell","docks","racks","rails","drop","wells","charger"}
-- heading 0 = east, 90 = south, 270 = north. Bay: model origin z -787.15 facing north; axle 0.8 ahead.
local bay = {-679, -787.95, 270}
best("bay -> rack aisle, facing north", DOCK, bay, near(-682.2,-815,270,0.5,5), false)
best("bay -> rack aisle, with the shown forklift there", {table.unpack(DOCK)}, bay, near(-682.2,-812,270,0.5,5), false)
best("bay -> round and back into the bay", DOCK, {-682.2,-815,270}, near(-679,-787.95,270,0.4,5), false)
-- rack places: axle position when lined up in front of rack 1 (west) and rack 2 (east), loaded; fork face 0.5 off -> load clear of beam
for _, z in {-828,-824,-819,-815} do
  best("aisle -> squared up at rack 1 (west), z "..z, DOCK, {-682.2,-805,270}, function(x,zz,t) return math.abs(zz-z)<=0.35 and math.abs((t-180+180)%360-180)<=2.6 and x<=-690+LOAD+0.8 end, true)
  best("aisle -> squared up at rack 2 (east), z "..z, DOCK, {-682.2,-805,270}, function(x,zz,t) return math.abs(zz-z)<=0.35 and math.abs((t-0+180)%360-180)<=2.6 and x>=-674.4-LOAD-0.8 end, true)
end
-- dock 2, loaded, facing south at the leveler, centred 1.75 off (first pallet), other staging place cleared
local D2 = {"shell","racks","rails","drop","wells","charger","fl1"}
best("aisle -> dock 2's door, loaded, lane empty", D2, {-682.2,-815,90}, near(-672,-789,90,0.5,3), true)
best("aisle -> dock 2, loaded, one pallet staged", {"shell","racks","rails","drop","wells","charger","fl1","staged"}, {-682.2,-815,90}, near(-672,-797.5,90,0.6,5), true)
best("turn right round in the cross aisle, loaded", {"shell","docks","racks","rails","drop","wells","staged","charger","fl1"}, {-682.2,-803,0}, near(-682.2,-803,180,1.5,5), true)
-- the ramp and the practice lane
local RAMP = {"shell","docks","racks","rails","staged","charger"}
best("dock floor -> down the ramp to its foot", RAMP, {-664,-800,270}, function(x,z,t) return z<=-820 and x<-661 end, false)
best("ramp foot -> into the van bay (rails as built)", {"shell","racks","rails"}, {-664,-815,270}, function(x,z,t) return x>=-655 and z<=-809 end, false)
best("  the same, backing down the ramp", {"shell","racks","rails"}, {-664,-815,90}, function(x,z,t) return x>=-655 and z<=-809 end, false)
best("practice lane: turn round, no cones, walk kept clear", {"shell","rails","walk","pracpallet"}, {-655,-819,270}, near(-655,-819,90,2,5), false)
best("practice lane: turn round, no cones, whole van bay", {"shell","rails","walk"}, {-655,-805,270}, near(-655,-805,90,6,5), false)
best("practice lane: through the cones", {"shell","rails","cones"}, {-655,-803,270}, function(x,z,t) return z<=-822 end, false)
