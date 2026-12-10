# Milestone 4A: physical customers, technical proposal

Written 2026-12-10, for approval before anything is built. Covers the eight points asked for, then
the Mrs. Henderson prototype plan. Nothing here changes pay, XP, skills, stars, job mechanics,
customer records or portraits.

## What the project has today

- **Customers are data only.** `src/shared/Config/NPCs.luau` holds the 16 customers (id, name,
  kind, address, jobs, call lines, portrait image id, level and star gates). They exist in the
  game only as phone calls, contacts and job sites. No customer has a body; there are no
  Humanoids in Workspace.
- **A working pattern for moving characters already exists: the dogs.** On a dog walk the server
  only sets a few attributes on the walker ("Dog", "DogName", ...). Each player's screen clones the
  rigged dog from `ReplicatedStorage.Dogs`, animates it and moves it itself
  (`src/client/Controllers/DogController.luau`). Nothing moves on the server every frame, and
  nothing is sent over the network while a dog walks. The customers can use the same approach.
- **Streaming is off** (`Workspace.StreamingEnabled = false`): every player's device loads the
  whole map. This matters for mobile later (see 6).
- **The player's own avatar** is a normal R15 Roblox avatar.

## 1. How to make the characters

**Recommended: Roblox's avatar generator (`generate_avatar`, the "npc" pipeline) in Studio.**
It makes a complete, rigged R15 character from a written description: body, head, hair and
clothing in one mesh. It is made for NPCs whose outfit never changes. The result is uploaded as
an asset to your Roblox account, so you own it. No Blender and no other software.

Other ways, and why not first:

| Method | Verdict |
|---|---|
| Avatar generator (above) | Best fit: natural proportions, one mesh, already rigged, owned by you. |
| Catalog pieces on a standard body (hair, clothing, glasses, face) | Quick, but looks like a player avatar, not a resident. The pieces belong to other creators. A fallback for single items (for example glasses). |
| Studio mesh generator plus auto-rigging (`generate_mesh` then `auto_setup_avatar`) | More control over shape, but two generation steps and more cleanup. A fallback if the avatar generator can't reach the look. |
| Blender | Not used. It needs your approval and adds a dependency. |

## 2. How close to the portrait it can get

The portraits are painted in a 3D-animated-film style. A real-time Roblox character won't match
them exactly. What I expect:

- **Will match well:** age and build, silver-gray wavy hair, skin tone, the lavender cardigan
  over a cream blouse, the friendly look.
- **Will be close but not identical:** the face (shape, smile, wrinkles) and the hair's exact
  curls. The generator works from a written description, not from the picture.
- **Might need a separate piece:** thin round gold glasses are small, and the generator may
  leave them out or make them thick. If so, I add them as a small attached accessory.
- **Not in the portrait, so you'd choose:** everything below the waist. My suggestion: a
  mid-calf heather-gray skirt, skin-tone tights and low brown walking shoes.

If the first result isn't close enough, I can generate again with a better description. Each
try takes a few minutes and makes one more asset in your account.

## 3. Rig and animations

- **Rig:** standard R15. It works with Roblox's animation system and the new joint system Roblox
  makes standard on 18 February 2027. Our code won't touch joints directly; it only plays
  animations, so that change won't break anything.
- **Idle and walk:** Roblox's own default R15 idle and walk animations, which any game may use.
  If the default walk looks too young for a 68-year-old, I'll generate a slower, gentler walk with
  the animation generator. It is published to your account.
- **Sitting and greeting** (a wave): made with the animation generator when they're first
  needed, which is likely after the prototype.
- **Later:** Roblox now recommends Animation Graphs, one animation asset that blends idle, walk
  and the rest. The code is written so a graph can replace the separate animations later. Graphs
  are built by hand in Studio's Graph Editor, so that would be a small task for you at the time.

## 4. Assets and their licenses

| Asset | Where it comes from | License |
|---|---|---|
| Mrs. Henderson's character | Avatar generator, uploaded to your account | Yours |
| Glasses (only if needed) | Built in the kit or generated, uploaded to your account | Yours |
| Idle and walk | Roblox's default animations | Free for any Roblox game |
| Gentler walk, wave, sit (if made) | Animation generator, published to your account | Yours |

No paid assets and no other creators' assets. Generating does upload new assets to your Roblox
account, and that is one of the things to approve.

## 5. How the customer system would work

**One customer, one record.** Bodies attach to the existing customer ids in `Config/NPCs`. A new
file, `Config/Residents.luau`, holds only what a body needs, keyed by that id:

- which character model (in `ReplicatedStorage.Residents`, like the dogs);
- named places: home, and later workplace and activity spots (porch, mailbox, garden, market,
  park bench), each a position and facing;
- the walking routes between those places, as lists of points along sidewalks and paths;
- a routine: which activity, where, for how long.

A test checks that every resident is a real customer, so no duplicate records can appear.
Portraits, jobs, relationships and saved stats stay where they are, untouched.

**Who decides, who draws.**

- The **server** decides what each customer is doing: "Mrs. Henderson walks from her porch to
  her mailbox, starting at server time T". It writes that onto one small attribute set per
  customer. It changes only when an activity changes, every 20 seconds or more. Nothing runs on
  the server every frame.
- Each **player's screen** draws the customer: it clones the model, works out where she is from
  the route and the start time, and plays idle or walk. Every player in the server works from the
  same route and the same server clock, so everyone sees her in the same place.
- The server can tell where any customer is at any moment from the same calculation. Later
  greetings and conversations can use it without the server moving anyone.

**Not getting in the way.**

- The drawn customers don't collide and can't be clicked or hit by tools or raycasts, so they
  never block doors, tools, job spots or players.
- While a player has an active job at a customer's property, that customer's routine sends them
  to spots outside the job area, such as the porch, or indoors.
- Routes keep to sidewalks and paths, away from job spots.
- Calls, jobs and contacts don't read or depend on the bodies, so all existing call and job
  behavior stays as it is.

**Routines without day and night.** A routine is a loop of activities with lengths, driven by the
server's clock. The sky stays at today's fixed afternoon. If day and night are approved later, the same routines get time
windows (morning at the market, evening at home) without being rebuilt.

**Ready for later, not built now.** Greetings, conversations, remembering returning players,
referrals and career introductions would read from the same resident record and position. Only
the parts needed for the prototype are built now.

**Any district.** Nothing is specific to Maplewood. A new district adds its residents and routes
to the same config.

## 6. Mobile and multiplayer performance

- **Network:** a few attribute changes per customer per activity, nothing per frame. Lower than
  the dogs.
- **Server:** no physics, no pathfinding during play, no per-frame loops. Routes are worked out
  ahead of time.
- **Devices:** each screen only animates customers near the player (within about 150 studs).
  Farther ones are hidden, so a phone animates a handful at most. Animation updates for distant
  characters are throttled by Roblox automatically.
- **Detail:** I'll measure the generated character's triangle and texture size. The budget is
  about 10,000 triangles and one texture per customer. If the generator comes in over that, I'll
  report it before going further.
- **Streaming:** it is off today. This system works either way, because the bodies are drawn on
  each screen rather than streamed. Turning streaming on for the whole map is a bigger, separate
  decision for later (4G testing is a good time).
- **SLIM** (Roblox's far-away stand-ins) only works with streaming on. It isn't needed here,
  since distant customers are simply hidden.

## 7. Size of the work

| Piece | Size |
|---|---|
| Mrs. Henderson's character (generate, check, maybe add glasses, tune size) | Small to medium. Depends on how many tries the look takes. |
| Resident system core (config, server activity state, client drawing and animation, test) | Medium. About the size of the dog system. |
| Her prototype routine (porch, garden, mailbox, short walks) | Small |
| Screenshots and idle/walk demonstration | Small |
| Each later customer | Small each, mostly generation and look approval |
| Routines across the neighborhood, workplaces | Medium, in later 4A/4B work |

## 8. Decisions for you

1. **Character method:** use the avatar generator (npc pipeline). It uploads the character to
   your Roblox account.
2. **Lower half of her outfit:** a mid-calf heather-gray skirt, skin-tone tights and low brown
   walking shoes, or something else.
3. **Face:** a static head (cheaper, fine for now), or a moving face (for expressions later,
   costs more).
4. **Drawn on each screen, never blocking:** the customers don't collide with anything. This is
   the safe choice for jobs and doors. It also means players walk through them, like the dogs.
5. **Animations:** Roblox's default idle and walk first, and a generated gentler walk only if
   the default looks too young.
6. **Her prototype routine:** porch, rose bed, mailbox and back, staying out of the yard during a
   job at 16 Oak Ln.
7. **Streaming stays off** for now, to be revisited in 4G.
8. **Roadmap numbering:** the roadmap's old Milestone 4 (Shopping and upgrades) and the ones after
   it move down one number, so Living Maplewood is Milestone 4. The checkpoint names don't change.

## After approval: the Mrs. Henderson prototype

1. Generate her character from a description built on the portrait (and the answers above).
2. Check her size next to a standard player avatar, and her triangle count. Add glasses if
   they're missing.
3. Build the resident system core and her routine at 16 Oak Ln.
4. Screenshots: front, side, back, outside her house, beside a player avatar. Plus a short
   recording of her idling and walking.
5. Tests, commit, and stop for your visual approval. No other customer is made until then.
