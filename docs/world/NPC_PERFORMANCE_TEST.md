# Resident performance stress test (Milestone 4A, 2026-12-10)

Can Maplewood draw many premium residents at once, and what will busy districts need? This
measured temporary copies of Mrs. Henderson in Studio playtests. Nothing was saved to the place:
the copies existed only during the playtests. Mrs. Henderson, the world, the lighting and every job
are unchanged, and streaming is still off.

## How it was tested

- **Copies:** 0 to 39 copies of Mrs. Henderson, plus Mrs. Henderson herself, for 1, 5, 10, 16, 25
  and 40 residents. A temporary script planned each copy's day on the server with the same rules and
  routine module as hers. It sent each plan to players the same way, as a text attribute updated when
  the plan changes. Each copy had her routine, shifted to its own spot around her yard (up to 40
  studs away, in a grid).
- **Drawing:** each player's screen drew the copies with the same steps as `ResidentController`:
  - the same model, untouchable parts and anchored root;
  - the same walk, idle, tend, mail and look animations, with the same blend, speed and upright fix;
  - the same ground rays, turning and drift cancel.
- **Visible:** every copy was within the 160-stud draw distance, from a fixed raised view of her
  street.
- **Tools:**
  - the MicroProfiler, read through Roblox's profiling library (time per engine system per frame);
  - Studio's `Stats` (frame times, triangles, draw calls, memory, network);
  - the Device Simulator for phone emulation.
- **Each population:** a 5 s settle, 8 s of profiling, then 10 s of frame and memory sampling.
  The server sampled its heartbeat and data sent over the same 18 s.

### What these numbers can and can't tell you

- **Studio isn't a phone, or even a normal client.**
  - The playtest runs the client, the server and Studio's own interface in one program on this PC.
  - Studio's interface alone took 35 to 60 ms of every frame here.
  - So the frame rates below (about 16 to 29 fps) are far below what the same PC gets in the
    Roblox app, and they swung a lot from run to run.
  - Use the per-system times, triangles, draw calls and memory to compare populations, not the
    fps.
- **"Phone emulation" is emulated, not a phone.** The Device Simulator only shrinks the screen to a
  phone's size (Samsung Galaxy A06, 705 x 338). I also lowered Studio's graphics quality to 3. It
  still runs on this PC's processor and graphics card.
- **No actual mobile device was tested.** That needs a published test build opened on a phone.

## Results

### The sweep (desktop, raised street view)

Client time per frame spent on the systems residents use (ms, from the MicroProfiler):

| Residents | Triangles drawn | Draw calls | Animation | Joints | Scripts (PreRender) | Render prepare + scene | Simulation | Resident-related total |
|---|---|---|---|---|---|---|---|---|
| 1 | 4,451,000 | 546 | 0.00 | 0.00 | 0.18 | 3.52 | 0.88 | 4.6 |
| 5 | 4,640,000 | 633 | 0.07 | 0.22 | 0.38 | 3.89 | 1.02 | 5.6 |
| 10 | 4,875,000 | 729 | 0.19 | 0.38 | 0.52 | 4.49 | 1.15 | 6.7 |
| 16 | 5,152,000 | 850 | 0.34 | 0.71 | 0.80 | 4.83 | 1.28 | 8.0 |
| 25 | 5,571,000 | 1,032 | 0.50 | 1.03 | 1.02 | 4.63 | 1.50 | 8.7 |
| 40 | 6,275,000 | 1,325 | 0.76 | 1.72 | 1.83 | 6.51 | 1.86 | 12.7 |

Frame rate and memory over the same runs (Studio, so read loosely):

| Residents | fps | Frame time median / 95th percentile (ms) | Client memory total (MB) | Animation memory (MB) | Instance memory (MB) | Instances |
|---|---|---|---|---|---|---|
| 1 | 25.9 | 11.7 / 78.8 | 1,332 | 63.6 | 135.0 | 96,011 |
| 5 | 25.1 | 14.3 / 81.6 | 1,285 | 63.7 | 135.2 | 97,475 |
| 10 | 16.9 | 66.4 / 141.0 | 1,313 | 63.9 | 135.6 | 99,305 |
| 16 | 19.9 | 12.3 / 95.7 | 1,358 | 64.3 | 136.2 | 101,501 |
| 25 | 19.6 | 57.0 / 115.4 | 1,329 | 64.8 | 137.0 | 104,795 |
| 40 | 18.3 | 55.6 / 107.0 | 1,367 | 65.8 | 138.3 | 110,285 |

What each extra resident costs (measured):

- **Triangles:** about 46,000 drawn, matching her 48,356 (the world from this view is 4.45 million).
- **Draw calls:** about 20.
- **Client processor time:** about 0.2 ms per frame (animation, joints, our script, render prep and
  simulation together). Our own drawing script is about 0.045 ms of that.
- **Memory (for a copy of the same character):** about 85 KB of instances, 56 KB of animation and
  365 instances.
  - Copies share her meshes and textures, so mesh memory didn't move (25 MB) and texture memory
    rose only 5 MB at 40.
  - A different customer brings their own meshes and textures (below).
- **The graphics card's waits** (Present and waitOnGpu) grew from about 41 ms at 1 resident to
  about 71 ms at 40. That growth is too noisy in Studio to give a per-resident number.

### Server, network and replication

| Residents | Server step (ms, avg / max) | Plan updates a minute | Plan data a minute | Server data sent (kbps) | Planning time per plan |
|---|---|---|---|---|---|
| 1 | 0.13 / 0.18 | none in the 8 s sample | none | 0.38 | n/a |
| 5 | 0.14 / 0.24 | 3 | 0.8 KB | 0.37 | 0.07 ms |
| 10 | 0.16 / 0.26 | 23 | 5.8 KB | 0.65 | 0.10 ms |
| 16 | 0.15 / 0.29 | 33 | 8.5 KB | 0.50 | 0.09 ms |
| 25 | 0.19 / 0.33 | 52 | 13.8 KB | 0.75 | 0.08 ms |
| 40 | 0.23 / 0.57 | 78 | 21.6 KB | 0.79 | 0.11 ms |

- Residents cost the server almost nothing: one small plan every 30 to 60 s each, and no movement
  sent while they walk. At 40 that's about 0.4 KB a second, shared by every player.
- Server memory didn't change, because bodies exist only on players' screens.
- The server ran at 16 to 31 steps a second in these playtests. That's Studio sharing one program
  with the client, not the residents: it was the same at 1 resident.

### Loading a body

- Making a body (copying the model, setting it up, loading 5 animations): 5.8 ms median, 8.8 ms at
  most, with her files already on this PC.
- Readying all her files when they're already downloaded: 292 ms.
- The first download on a new device couldn't be measured, because Studio already had them. It
  depends on the connection: 15 meshes and 45 texture maps per customer.
- Several bodies built in one frame add up. 40 at once is a pause of about a quarter to a third of
  a second.

### While a player works a job

Gardening job at 16 Oak Ln accepted, player walking between the beds, normal follow camera:

| Residents | Triangles | Draw calls | Frame processor time (ms) | fps | Median / 95th (ms) | Animation + joints + scripts (ms) | Server step (ms) |
|---|---|---|---|---|---|---|---|
| 16 | 4,633,000 | 650 | 21.8 | 27.4 | 20.2 / 86.0 | 2.7 | 0.22 |
| 40 | 5,161,000 | 931 | 51.7 | 18.7 | 76.5 / 105.2 | 4.5 | 0.22 |

The job ran normally. Mrs. Henderson walked to her safe spot and stayed there, and nothing errored.

### Phone emulation (Samsung Galaxy A06 screen, quality 3; emulated, same PC)

| Residents | Triangles | Draw calls | fps | Median / 95th (ms) | Resident-related processor time (ms) |
|---|---|---|---|---|---|
| 1 | 4,612,000 | 560 | 28.9 | 11.4 / 65.6 | 4.3 |
| 16 | 5,324,000 | 866 | 24.3 | 43.0 / 78.4 | 7.2 |
| 40 | 6,417,000 | 1,330 | 18.9 | 35.6 / 101.6 | 11.2 |

Almost the same as desktop. A smaller screen and a lower quality setting don't change what has to
be drawn: the triangle count stayed at about 4.6 million. A real phone's processor and graphics
chip are several times slower than this PC's.

### Other things tried at 40 residents

- **Draw distance 80 instead of 160:** 29 bodies drawn instead of 40, 5.77 million triangles
  instead of 6.28 million, 1,110 draw calls instead of 1,325. The savings scale with the number of
  bodies hidden.
- **No shadows on residents:** no difference. Studio wasn't drawing shadows at all here (0 shadow
  draw calls).
- **Mesh detail set to "Performance":** no difference (6.43 million triangles before and after).
  The engine keeps full detail within 250 studs, and residents are never drawn beyond 160.
- **Roblox's own animation throttling:** none of the 39 copies was throttled.

## Answers to the six questions

1. **Roblox's built-in level of detail.**
   - `MeshPart.RenderFidelity = Automatic` (hers already) keeps full detail within 250 studs, so it
     never reduces a resident we draw. Confirmed above.
   - SLIM, Roblox's distance stand-ins, excludes anything with a Humanoid or animations, and its
     avatar version covers player characters only. The docs explicitly exclude NPCs.
   - What does help: identical copies of one character drawn together (same mesh and same textures
     batch), smaller textures (a 512 map is a quarter of a 1024 one), and drawing fewer bodies.
2. **Lighter versions without Blender: not practically.**
   - Roblox has no mesh simplify tool, in Studio or in scripts.
   - Editable meshes can remove triangles, but we'd have to write our own simplifier in Luau.
   - Edited meshes only exist while the game runs, need "Enable Mesh / Image APIs" switched on,
     and fail when a phone's memory budget runs out.
   - Saving an edited mesh as a real asset is still in beta.
   - The avatar generator has no detail setting.
   - The practical way is a free mesh tool such as Blender: reduce each body part keeping its
     texture layout, then upload to the same account. That needs your approval.
3. **Distance-based animation throttling: we'd build it ourselves.**
   - Roblox's automatic throttling applies to models moved by the server, not to bodies a player's
     screen creates. None of ours was throttled.
   - Our own version: residents beyond about 60 studs update less often, and beyond about 100
     studs hold a still pose while gliding.
   - Animation and joints were 2.5 ms of the 12.7 ms at 40 residents, the part this would save.
4. **Adaptive draw distance for weaker devices: yes, by measured frame time.**
   - Roblox doesn't tell a game how strong the device is. Its saved quality setting is just the
     player's preference, and the docs say not to base visuals on it.
   - The reliable signal is the frame time the player is actually getting (`Stats.FrameTime`),
     smoothed over a few seconds.
   - Plan: draw the nearest residents first, and step the draw distance down (160, 110, 80) and the
     number of bodies (for example 16, 10, 6) when frames run slow. Step back up when they recover,
     with a gap between the two thresholds so it doesn't flicker.
5. **Separate budgets: yes.**
   - **Named customers** (16 in Maplewood, the people players meet and work for): keep the
     premium look. About 50,000 triangles today; 25,000 to 30,000 once reduced. One texture set at
     1024 for the face and torso, and 512 for arms, legs and feet. All 5 animations.
   - **Ambient pedestrians** (the crowds in busy districts): about 8,000 to 12,000 triangles. A few
     shared bodies with clothing color variations, so copies batch and share textures. Walk and idle
     only. Drawn only within about 80 to 100 studs.
6. **Streaming: not for the residents, but likely for the world.**
   - Streaming wouldn't touch the residents: bodies a player's screen creates are never streamed
     out.
   - The real cost here is the world. It draws 4.5 million triangles from her street before any
     resident, 16 residents add 16% more, and Roblox's example budget for a low-end phone is about
     1 million.
   - Streaming would lower memory and join time, and it's the requirement for SLIM, which can
     replace distant houses and trees with cheap stand-ins.
   - It is a big change: our client scripts that look up world parts directly would need checking
     and fixing first.
   - Worth a separate, careful trial before the commercial and financial districts, not now.

## Recommended approach

1. **Go ahead with the 15 customers at today's quality.**
   - They live at their own houses across the neighborhood, so a player rarely has more than 3 to 6
     of them within 160 studs.
   - 16 all visible at once measured about 3.4 ms more processor time per frame here and about
     700,000 more triangles. That's affordable on desktop.
2. **Make three small, safe changes to how bodies are drawn** (no gameplay change):
   - build at most one new body per frame, so a group coming into view doesn't cause a pause;
   - keep bodies that go out of range for reuse instead of destroying and rebuilding them;
   - add distance throttling: fewer updates beyond 60 studs, a still pose beyond 100.
3. **Add the adaptive draw distance and body count** from item 4, so phones protect their frame
   rate automatically.
4. **Approve Blender** (free) for one job: reduce the customers' meshes to about 25,000 to 30,000
   triangles and shrink the arm, leg and foot textures to 512. Same look at play distances, about
   half the drawing cost, a quarter of the limb texture memory.
5. **Before pedestrians or busy districts:** set the pedestrian budget above, then trial streaming
   and SLIM for the world in a copy of the place.
6. **Test on a real phone** once 4 to 6 customers exist. That needs a published test build opened
   on your phone, which is your step.

### One open risk: texture memory for 16 different customers

- Copies of one customer share textures, so this test can't show it.
- Each generated customer has 45 texture maps at 1024. Full size, that could be tens of MB per
  customer. This is an estimate: Roblox lowers texture detail by distance and device memory, so
  real use is lower.
- Measure it as soon as the second customer exists. Shrinking the limb textures (item 4) is the
  fix if it's high.

## Studio settings touched during the test

- The Device Simulator is back to the normal view.
- Studio's graphics quality (File > Studio Settings > Rendering > Quality Level) can't be set back
  to Automatic from a script. It is on the highest level (21) for now; set it back to Automatic
  there.
