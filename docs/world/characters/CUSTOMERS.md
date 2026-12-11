# The other 15 customers (Milestone 4A)

Built on 2026-12-10, after the Mrs. Henderson prototype ([HENDERSON.md](HENDERSON.md)) and the
performance test ([../NPC_PERFORMANCE_TEST.md](../NPC_PERFORMANCE_TEST.md)) were approved. They
follow [../CHARACTER_STANDARD.md](../CHARACTER_STANDARD.md): generated with Roblox's avatar
generator (npc pipeline, static head, standard R15) from a written description of each approved
portrait, arms re-posed from the generator's A-pose, kept in `ReplicatedStorage.Residents.<id>`
with `NpcId` set. Their portraits, customer records, jobs and pay are unchanged.

The portraits were the reference, but faces don't have to match exactly: each body keeps the
portrait's age, build, hair and clothing so the customer is recognizable.

## Shared setup

- **Animations:** everyone uses Roblox's default R15 walk and the four made for Mrs. Henderson
  (Idle with relaxed arms, Tend, Mail, Look). They fit every body, since all share one joint
  layout.
- **Walks:** adults walk at 5 studs a second with 70% of the default walk over their standing pose
  and an 8-degree upright fix. Older customers (Mr. Brooks, Mrs. Grant, Mrs. Morgan) take Mrs.
  Henderson's gentler walk: 3.4 studs a second, 60%, 10 degrees. Each body's pace is measured
  (`PACE` in `Config/Residents.luau`).
- **Homeowners** share one layout, as every lot on Oak Ln and Birch Ct is laid out alike: porch,
  front walk, sidewalk, mailbox, both beds, a lawn spot, the driveway and the house corner by it.
  During a job they wait on the lawn facing the house, or by the driveway corner for mowing and
  leaf blowing, moving over to the driveway now and then (the driveway is never mowed or blown).
- **Waiting during a job** (since 2026-12-10, after Mr. Alvarez was seen standing still through a
  whole mowing job): nobody holds one pose for the whole job. The wait comes in short moments of 3
  to 10 seconds, never the same kind twice running: turning to watch the player work (when they're
  within 70 studs), standing at ease, looking around, a small step of about a stud (only on open
  ground: not behind a counter, on the apartment porch or by the curb), or a walk to their other
  waiting spot. They use only the animations they already have and stay off the work
  (`WAITING` in `Config/Residents.luau`).
- Every spot and walk was checked in the world for room (trees, fences, walls, the fountain rim,
  door frames, the bike rack).

## Routines

| Customer | Where | What they do | Waits during a job |
|---|---|---|---|
| Mr. Alvarez | 12 Oak Ln | Busy coach dad: porch, checks the driveway, waits at the street, mail, looks over the lawn. Short stops. | Lawn; driveway corner for mowing and leaves |
| Priya Shah | 14 Oak Ln | Loves her car: long looks along the driveway, porch, studies the house, mail, street. | same |
| Mr. Brooks | 18 Oak Ln | Retired mail carrier with a bad knee: long porch sits, the mail, both beds, the street. Older walk. | same |
| Ms. Rivera | 3 Birch Ct | Loves bright flowers: mostly tending both beds, porch, looks at her flowers, mail. | same |
| Mr. Nguyen | 5 Birch Ct | Methodical engineer: studies his lawn's lines and the driveway, porch, mail, street. | same |
| Mrs. Grant | 7 Birch Ct | Grandmother: porch, both beds, looks over the house, mail (on the street side, as her tree stands behind the mailbox). Older walk. | same |
| Ms. Kim | 9 Birch Ct | Travel blogger: porch, takes in the street, "photos" of the house, mail, driveway. | same |
| Mrs. Morgan | Maplewood Apts 1B | The east end of the stoop (the only one who spends time there, clear of both doors), the west flower bed, looks toward the park, the curb. Older walk. | On the stoop |
| Mr. Davis | Maplewood Apts 2A | Night-shift nurse on a break: by the curb looking down Oak Ln, the curb, the corner, the east bed. | At the curb |
| Miss Reed | Maplewood Apts 2B | Plant lover: tends both raised beds, the sidewalk at either end of the front. | West end of the front |
| Mr. Russo | Maple Market | Inside since 4D: mostly at the till behind the counter; the shelves, produce, dairy, bakery, inside the door. | At the till |
| Mr. Cooper | Spoke & Pedal | Inside since 4D: mostly at the till behind the counter; looking over the floor bicycles, the window, inside the door. | At the till |
| Miss Harper | Threads | Inside since 4D: mostly at the till behind the counter; the clothing racks, the window, inside the door. | At the till |
| Mr. Collins | Community Center | Greets visitors at reception in the lobby (since 4D), the job board, the portico door and forecourt, the flag, the south garden, the street. | At reception |
| Mrs. Foster | Maplewood Park | The entrance, tends the two planted beds by the entrance (10 to 18 s at a time), the fountain, looks over the lawns, the playground path. | At the fountain; at the entrance for mowing |

The three apartment neighbors each have their own spots, so two of them never stand in the same
place.

## The bodies

Every body is the generator's standard R15 (about 6 studs tall with hair), owned by the place owner
(checked on the head mesh), with the arms lowered from the generator's A-pose into a natural
hang. Pace is the walk animation's speed at the body's walk weight (see
[CHARACTER_STANDARD.md](../CHARACTER_STANDARD.md), "Animations"). Colors and details that drifted
from the portraits are also listed in [UPGRADE_BACKLOG.md](../UPGRADE_BACKLOG.md).

| Customer | Triangles | Gait | Pace | Notes |
| --- | ---: | --- | ---: | --- |
| Mrs. Henderson | 48,356 | older | 4.9 | The prototype; see [HENDERSON.md](HENDERSON.md). |
| Mr. Alvarez | 50,728 | adult | 7.6 | Polo came out nearly black, not burgundy. |
| Priya Shah | 48,558 | adult | 8.3 | Good match: sage blouse, navy trousers, tan flats. |
| Mr. Brooks | 50,205 | older | 6.3 | No glasses from generator: dark rectangular frames added (wire parts). |
| Ms. Rivera | 47,979 | adult | 8.0 | Straw hat, blue blouse, capris; hair and skin darker than portrait, hat band plain. |
| Mr. Nguyen | 48,762 | adult | 7.9 | Oxford, chinos, loafers; looks younger than 50, no gray at sides. |
| Mrs. Grant | 47,287 | older | 7.2 | Navy blouse, gray slacks, pearls; hair light brown, not honey-blonde; walks at 3.8 (long legs). |
| Ms. Kim | 51,940 | adult | 7.6 | Good match: black bob, cream blouse, light jeans, white sneakers. |
| Mrs. Morgan | 49,440 | older | 5.0 | Silver curls, powder-blue cardigan, floral blouse, navy skirt; no glasses from generator: round gold frames added (wire parts); short legs (hip 2.0). |
| Mr. Davis | 51,514 | adult | 7.6 | Tousled hair, stubble, charcoal hoodie, gray tee; no glasses from generator: thick black frames added (wire parts). |
| Miss Reed | 48,473 | adult | 7.1 | Puff bun, gold hoops, mustard top, jeans; expression reads worried rather than a big smile. |
| Mr. Cooper | 50,019 | adult | 7.3 | Light brown hair and beard, open shirt over white tee, olive trousers; shirt reads dark navy rather than denim. |
| Mr. Russo | 48,073 | adult | 6.8 | Wavy hair, full beard, rolled sleeves, apron; apron bib white with only the lower half green, beard dark not salt-and-pepper. |
| Miss Harper | 50,768 | adult | 8.0 | Auburn hair, black blazer, beige top, black trousers, ankle boots; hair pulled back rather than shoulder-length. |
| Mr. Collins | 50,838 | adult | 7.3 | Gray hair and beard, navy blazer, light blue shirt; nose has a slight purple tint; no glasses from generator: thin dark frames added (wire parts). |
| Mrs. Foster | 40,376 | adult | 7.6 | Good match: curly hair pulled back, olive utility shirt, white tee, khakis, hiking boots. |
| Mr. Wilson | not measured | adult | 7.6 (estimate) | Added 2026-12-11 for Hartwell Hardware. Try 3 of 4: maroon polo front and back, khakis, brown work boots, grey beard. Try 2 had a light grey shirt back; tries 2 and 4 are in `ServerStorage.ResidentDrafts`. Prompts are in [../BUSINESSES.md](../BUSINESSES.md). |

All 16 together: about 783,000 triangles if every one were drawn at once. In play, at most 16 are
drawn (10 or 6 when frames run slow), nearest first, and distant ones update less often.

## Tested (2026-12-10)

- **Playtest in Studio:** all 16 residents have live plans; each screen draws the nearest ones and
  their bodies sit on the ground at their spots. No errors from the residents' scripts.
- **A job at a property:** rang Mr. Collins's window-cleaning call and accepted it. Within 2 s he
  switched to waiting, and stood exactly on his portico spot (42, -118). After the job was
  cancelled he walked off to the flagpole and carried on.
- **Screenshots** of all 16 in their routines are in `captures/customers/` (not committed).
- **Found and fixed during the shots:** the three apartment neighbors faced the building instead
  of the street when "watching the street" (the point they faced was on the wrong side of
  Oak Ln).
- **Frame rate:** Studio was running slowly this session (about 137 ms a frame with no residents
  in view), so frame numbers from this playtest say nothing about the residents. Hiding the drawn
  bodies didn't make frames any quicker, so they weren't the cause. The performance test
  ([NPC_PERFORMANCE_TEST.md](../NPC_PERFORMANCE_TEST.md)) remains the reference.
