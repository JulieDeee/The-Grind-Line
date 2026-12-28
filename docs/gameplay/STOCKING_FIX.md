# Something to stock: the fix for deliveries that put boxes away (Gameplay, 2026-12-27)

**Status: a small first fix is ready on main and not in Studio yet (section 0). The rest is a proposal.** From the code, the builders' files and World's survey. The check in the game waits until Studio is free.

**Julie, verbatim (playtest, 2026-12-27):** "i did a delivery job that went to maple market and it had me stock the shelves but there wasnt anything to stock"

## 0. The small fix, ready first

Julie couldn't finish the job ("No, I got stuck"), so this part comes before the rest (Executive Development, 2026-12-27).

- **The guide leads to each box's place,** one after the other, from the hand-over on. Its pin says where: "Behind the counter", "Store room", "Behind the front desk", "Buffet table", "Garment rail", "Behind the desk".
- **The steps say it too:** "Put the produce away, behind the counter". No step says "shelve" or "stock" any more, and the trays aren't sent to a buffet that isn't there at Town Hall.
- **The next box's place is outlined:** a pale copy of the box where it will stand, in a bright gold line that shows through the counter. One at a time, the same place as the pin. The small gray crosses are gone. (A separate small part: it can go in with the rest or by itself.)
- **All eight deliveries have it.** The places, the pace, the pay and the XP haven't changed.
- **Tests:** a new one plays all eight from pickup to pay by going only where the pin points, to both places where a delivery has two. 697 pass.
- **Still to see in Studio:** the trail round each counter, on a simulated phone.

Still missing after it: a stack of boxes to take from, and a box in the hands. That's section 3.

## 1. What's wrong

Both jobs that go to Maple Market do this: **Market Restock** ("Stock the produce stand") and the **Dry Goods Run** ("Shelve the dry goods"). After the hand-over:

1. **The hands are empty and no boxes stand anywhere.** The delivery disappears at the counter. A box shows only once it's in its place.
2. **Nothing leads the player there.** The guide switches off after the hand-over. The player is in front of the counter, and the first five places are on the floor behind it, about 8 studs away.
3. **The places are nearly invisible.** Each is a gray cross half a stud wide, on a pale marble floor.
4. **The words are wrong.** Nobody goes to the produce stand or a shelf. Six boxes go along the wall behind the counter and three on the counter.

**Is something broken as well?** In the code, no: both jobs have their nine places, five for the first load and four for the second, and each box is made when its place is reached. **I haven't seen that on a
phone yet.** It's the first thing I check in Studio, in both jobs and both loads.

## 2. The other places

All eight deliveries that put boxes away share points 1, 2 and 3.

| Delivery | Where | The words | Do they fit? |
|---|---|---|---|
| Market Restock | Maple Market | "Stock the produce stand" | **No:** the floor behind the counter |
| Dry Goods Run | Maple Market | "Shelve the dry goods" | **No:** the same floor, and the counter |
| Hartwell Restock | Hartwell Hardware | "Shelve the hardware" | **No:** the floor along the back wall |
| Shop Parcels | Spoke & Pedal | "Shelve the parcels" | **No:** the floor under the slat wall |
| Catering Drop | the bandstand | "Set the trays out on the buffet" | Yes, on two buffet tables |
| Catering Drop | Town Hall | "Set the trays out on the buffet" | **No:** the floor behind the reception counter |
| Kitchen Supply Run | The Copper Spoon | "Put it away in the store room" | Yes |
| Garment Collection | Star Laundry | "Hang the garments on the rail" | Yes, but the rail is 20 to 24 studs from the counter with nothing leading there |
| Linen Delivery | the Community Center or Town Hall | "Put the linen away" | Yes |

## 3. The fix

**Step 1, for all eight. Gameplay only, apart from one spot at each place.**
- **The boxes stand in a stack** by the counter after the hand-over, and the stack gets smaller as you work.
- **You carry one at a time.** Walk up to the stack and a box is in your hands. Set it in its place and it stays there. Car-Trunk Orders already works this way, so most of it exists.
- **The guide leads the way:** to the next place while you hold a box (section 0 does this part), and back to the stack when you don't.
- **The next place is easy to see:** a bright outline as big as the box, one at a time, instead of nine small crosses.
- **The words say what you really do** (section 0).

**Step 2, for Maple Market. World surveys it first.**
- **Market Restock goes to the produce tables** by the windows, and the **Dry Goods Run to the aisle shelves.** The words "Stock the produce stand" and "Shelve the dry goods" come back then.
- **The shelves and tables are full,** and the gaps between shelves are too low for a box. Nothing in the shop is removed, so the boxes would stand at the foot of the tables and at the ends of the
  shelves, out of the shoppers' way. World says where nine of them fit.
- **If they don't fit,** step 1's words stay.

**What World marks:** a place for the stack at each of the eight, and step 2's places. None of these boxes is solid, so nobody can get stuck on one.

## 4. Time and pay

- **Pay and XP stay as they are.**
- **I expect 5 to 15 seconds more** on the longest jobs, from walking back to the stack. I time all eight in Studio. If one passes its next 15-second step, that goes to Executive Development.

## 5. Order

1. When Studio is free: the check on a simulated phone, both Maple Market jobs, both loads.
2. After a yes: step 1, with its tests. It goes in the version after the coming save.
3. World's survey, then step 2.

Maple Market Westbridge's planned job **Stock the Shelves** should start with this way of working, not with the crosses.
