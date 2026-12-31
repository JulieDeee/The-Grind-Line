# Julie's decisions, 2026-12-31

*(Kept by Executive Development. Julie's own words are in quotation marks; the rest is how the departments carry them out.)*

1. **Opening Level 15.** Asked: "Open Level 15 in the version you publish next?" Julie: "Yes, open it".
   - Julie was told it brings the whole properties, the six single jobs, rowing with its medals and points, and 6,500 XP from Level 14 to 15.
   - It goes in as `Levels.LEVEL_15` and `Boats.OPEN` true, in a save of its own after version 168. Steps and the way back: `docs/gameplay/LEVEL_15_BUILD.md`, "Opening Level 15".
   - **The helper isn't part of this yes.** `Helper.OPEN` stays false. The helper's look, and creating the 199 Robux product with its name and description, are still Julie's to decide.
   - Julie publishes it.

2. **The T&L Academy's new rooms and the Copper Spoon's dry store.** Verbatim: **"approve the new academy layout and take out the middle shelf in copper spoons
   dry storage"**. Shown first: the plan today and proposed, the classroom, the break room, the floors side by side, and the dry store from above.
   - **The Academy, confirmed:** the layout in `ACADEMY_ROOMS_PROPOSAL.md` (branch `transport/academy-rooms`, 2fc1f174). The classroom, also the briefing room, is downstairs; the break room is
     upstairs. What Julie was told comes out: 22 of the 38 chairs, one desk, 8 of the 12 classroom computers, the old vending machine and the old kitchen counter. Nothing else comes out.
   - **The floor, read as (told to Julie):** oak, as drawn and recommended. Julie didn't name it. Grey vinyl is one setting (`AC.ROOM_FLOOR`) if Julie prefers it.
   - **The dry store, confirmed:** the middle shelf comes out with its stock. The wall shelves and the crate stay, and dust stays in that room.
   - **The jobs** (AcademyInside, AcademyCare, CopperSpoonSweep, CopperSpoonInside) are timed again. A pay change goes to Julie first, with old and new figures.

3. **The bakery's name.** Verbatim: **"Buttercup Bakery"**. It's the bakery on Restaurant Row (site 17), and closes the question left open in `APPROVALS_2026-12-30.md`, item 8.
   - **Checked (web, 2026-12-31):** a few small independent bakeries use the name or one like it (Buttercup Bakery in DeLand, Florida; Buttercup Bake Shop in New York). No game and no
     trademark by that name turned up; the trademark register itself wasn't searched. The game's sign gets its own look, nothing like theirs.
   - **Not answered by this:** the drawings of sites 17, 18 and 22.

4. **The bank's name.** Verbatim: **"yes use First Westbridge Bank"**. It's the bank branch on site 18, in place of "First Bank", which several real banks use. All six downtown
   places are now named: Fountain Coffee, Piazza Kitchen, Westbridge Grill, Buttercup Bakery, First Westbridge Bank, Doggie Daycare. The drawings of sites 17, 18 and 22 still wait for
   Julie. On the phone, the app stays "Wallet".

5. **The grill's new name.** Verbatim: **"lets change westbridge grill to WB Grill"**. The grill on Restaurant Row (site 17) is **WB Grill**. It replaces "Westbridge Grill" in
   `APPROVALS_2026-12-30.md`, item 8, and in item 4 above.

6. **Restaurant Row (site 17), as drawn.** Verbatim: **"approve the restaurant row drawings"**. It's picture 48 (`westbridge/48-restaurant-row.svg`, `DOWNTOWN_SITES_17_18_22.md` section 1).
   - **Confirmed:** the order (Fountain Coffee on the boulevard corner, Buttercup Bakery, Piazza Kitchen, WB Grill), the four looks, the insides as planned, the terraces with 30 tables on Bridge Square's
     south walk, the four movable benches out and two bins moved 8 south, and the service lane behind with its new drive to Commerce Way.
   - **Not part of this yes:** the bank and pet daycare (picture 49), the business units (picture 50), new generated pieces (each needs Julie's yes), jobs, pay, customers, and Ms. Sterling's role.

7. **Rowing's Figure Eight, after Julie rowed it.** Verbatim: **"i tested rowing last night and the figure 8 needs work"**, then, asked what went wrong: **"i couldnt tell which way to go
   especially when i was supposed to go to the yellow bouy in the middle"**.
   - **Seen in the code:** the gold arrow stands over the next buoy only, so it's off the screen when that buoy is. Nothing on the water shows the way. The Figure Eight turns almost 90 degrees at the
     buoy before the middle and at the one after it.
   - **To be fixed:** the way to the next buoy has to be plain at every moment, on all four courses. Transportation & Logistics does it.
   - **Unchanged:** the course, its 29 buoys and its rewards. Executive Development also suggested one lap less, with less XP to match; Julie hasn't answered that.

8. **The bank and the pet daycare (site 18), as drawn.** Verbatim: **"approve the bank and pet daycare drawings"**. It's picture 49 (`westbridge/49-bank-and-pet-daycare.svg`,
   `DOWNTOWN_SITES_17_18_22.md` section 2).
   - **Confirmed:** First Westbridge Bank on the boulevard corner, the shared car park with 6 stalls and a delivery bay, Doggie Daycare with its yard toward the Commons, both looks and insides as planned,
     and the two lamps stepping back.
   - **Still a choice, asked back:** the dogs' way to the Commons. A is a gate and a short path across the grass to the Loop (recommended, new on the Commons); B is the sidewalks. The yard's south-east
     corner is planned for either until Julie answers.
   - **Not part of this yes:** the business units (picture 50), new generated pieces, the dog bowls (Julie sees pictures first), jobs, pay and customers.
   - **Order (Executive Development):** Restaurant Row first, then this.

9. **The dogs' path to the Commons.** Asked: "Should the dog yard get its own gate and path to the Commons?" Julie: **"Yes, add the path"**. Option A on picture 49: a walk-out gate at the yard's
   south-east corner and a path across the grass to the Commons Loop, both 6 wide, the path 23 long. It closes the choice left open in item 8.

10. **Nine new 3D pieces for the downtown places.** Asked: "Can World make the nine new 3D pieces for Restaurant Row, the bank and the daycare?" Julie: **"Yes, make all nine"**. Generated with Studio's
    own generator, and uploaded as part of that. Site 17: an espresso machine in light steel, a table umbrella (green, blue and cream), a round bar stool, and a wood-fired pizza oven with a tiled dome on a brick
    base. Site 18: a cash machine without a real bank's name, a round steel vault door that stays shut, a low open kennel, a round dog bed in two sizes, and an agility tunnel. **Julie sees pictures of each
    before it stays in the game.** Not included: any other generated piece, and the dog bowls, whose pictures come first.

11. **More bike lane painting, and jobs at Restaurant Row.** Julie, verbatim: "are we building the restaurants, bakery and the coffee house so we can incorporate jobs? Also we can add more bike lane painting to the
    different levels. make them in a completely different area and you could have them pressure clean first then paint. or paint a longer strip".
    - **Decided:** more bike lane painting, spread over the levels, each in a completely different area from the two there are (Commerce Way, 132 long; Gateway Drive, 144 long; both Level 14), with a pressure wash
      before the paint or a longer strip.
    - **Proposed, not approved:** which streets, levels, times, pay and XP. Executive Development's suggestion: Market Street at 16, North Avenue at 18, Westbridge Boulevard at 19, which has the fewest new jobs.
    - **Restaurant Row:** two deliveries at 18 are on the approved list (Restaurant Row Round, Meals Out). The rest (windows, terraces, sweeping, back yards, inside cleaning; DOWNTOWN_SITES_17_18_22.md section 6.2)
      are ideas. Gameplay writes them up for Julie as one list.

12. **The yellow spots, watering and weeds (Julie's playtest of the live version).** Julie, verbatim: "when i was playing last night there were some issues with the yellow spot showing up for every missing weed in the
    flower gardens / herb gardens i was cleaning. which make it hard to actually find the weeds. the yellow spot was too much i think it should only help when your almost complete and there are maybe 2 spots left. Also
    when watering the plants they did not enlarge like in other gardening jobs so you dont know which one you watered. also the flowers/ weeds seem to take a min to go away" and "same thing happened with windows. the
    yellow spot showed up for each window."
    - **Decided:** the yellow spot points out single pieces only when the last two are left, in the gardens and on windows. For windows this replaces the 2026-12-28 repair (the pin on the next window from the start).
    - **Decided:** a watered plant shows it by growing, as in the other gardening jobs.
    - **To fix:** pulled weeds go at once.
    - **Executive Development's detail:** the same rule for litter, dust and leaves; the trail still leads to the job, to its next stop, and to work that's far off; the counts on the job card stay.

13. **Owning a company at Level 17, all eight decisions.** Asked with eight recommendations (`docs/business/LEVEL_17_BUSINESS_PLAN.md`, section 13). Julie: **"yes to all 8 right now"**.

    | # | Approved |
    |---|---|
    | 1 | Grounds Care, Cleaning and Property Care open first; Car Care at 18 |
    | 2 | $2,000 to register and $3,000 for the unit, once. No rent |
    | 3 | Contracts pay each job's normal pay; one visit after every three other jobs |
    | 4 | Employees from Level 18, two at the most, working only while the player works and giving no XP. The company keeps 40% of what they earn, about $340 an hour each. **$2,500 to hire one** (the plan had $5,000; Executive Development recommended $2,500, and that's what was asked) |
    | 5 | Start at 17, first employee at 18, regular customers at 19, second employee and the company truck at 20. A second company and a manager wait for Cedarbrook |
    | 6 | Players type their company's name, through Roblox's filter, with ready names to pick |
    | 7 | One Wallet, with the company's books beside it |
    | 8 | The business units' building (site 22) as drawn on picture 50 |

    **Each still needs its own yes:** what the callers say, the phone's new pages, the employees' looks and names, what's inside the unit, any new 3D piece, the medal's upload, the truck's price, and opening it.
    Site 22 is built after Restaurant Row and site 18.

14. **The nine pieces, seen in pictures.** Asked: "Keep eight of the pieces and remake the pizza oven in a softer terracotta?" Julie: **"yes terracota color please remake"**. The eight stay as made and may be placed; the
    bar stool's red is darkened a little, as shown to Julie. The pizza oven is generated again, same shape, matte terracotta tiles; Julie sees the picture before it's placed.
    **Still open:** the bank and daycare's car park with a wider drive and five spaces instead of six (`BANK_AND_DAYCARE_VANS.md`, plan A). Asked on 2026-12-31.

15. **The bank and daycare's car park: five spaces.** Asked: "Is five parking spaces with a wider driveway OK for the bank and daycare?" Julie: **"Yes, five spaces"**. Plan A of `BANK_AND_DAYCARE_VANS.md`: the drive
    16 wide instead of 12, one drop-off space instead of two, and the delivery bay 6 further south. It closes the point left open in item 14.

16. **The company pages (Level 17).** Asked: "Do you approve the company pages, the callers' lines and the ready-made names?" Julie: **"SO FAR ALL THE PAGES TO START A BUSINESS LOOK GOOD BUT WE WONT KNOW HOW it actually looks and feels until it is
    built. i do approve so far. also i think the helper should get 40% of pay and you should get 60%. approve what the callers say. we did make business ones can you check."**
    - **Approved to build:** the nine sheets of 2026-12-31 (branch phone/business-pages, ace8d203), with the ready names on them, and every line in `docs/business/COMPANY_PAGES.md` section 4. Julie looks again when it's built, before it opens.
    - **Changed:** an employee (picture 9, Level 18) keeps **40%** of what their stop pays and the company keeps **60%**. It replaces the 60/40 of item 13, point 4. Everything else about employees stays: $2,500 to hire, two at most, only while the
      player works, no XP, $315 at most for their stop.
    - **The Business icons exist:** one for each of the 23 packs, and `assets/Icon Packs/sliced/metallic_business.png`, the blue one with the silver bars and gold arrow. **Still open:** using the blue one for Standard, and uploading them.

17. **The seven flower-bed jobs that got quicker keep their pay.** Asked: "Leave the pay as it is on the seven flower bed jobs that got quicker?" Julie: **"keep the pay for the flower jobs"**. Pay, XP and the work stay as they are (`docs/gameplay/LIVE_FIXES_2026-12-31.md`, choice A).

18. **The Business icons.** Asked: "Upload all 24 Business icons, with your blue one on the standard phone?", with "Match the plain ones" as the other choice. Julie: **"yes upload all and match the plain one"**.
    - **Upload now:** the Business picture of each of the 23 packs, cut as shown in `captures/business-icons-2026-12-31/the-business-icons.png`.
    - **Standard's:** Department 12 draws a plain white rising chart on blue in the Standard set's own style. Julie sees it before it's uploaded, as offered. The blue metal one (`metallic_business.png`) isn't needed then, so it isn't uploaded; the file stays.

19. **The terracotta pizza oven: change the top.** Asked: "Use this terracotta oven at the Piazza Kitchen?" Julie: **"i like this but the whole top needs to be terracota i dont like the look with the white in it"**.
    - **Confirmed:** the oven's look otherwise, and a top that is all terracotta with no white in it.
    - **Executive Development's reading, told to Julie:** the top is the dome and the arch round the opening; the brick base, the pale stone shelf and the black flue stay. World makes it; Julie sees the pictures before it's placed.

20. **More bike lanes, Restaurant Row's jobs and its owners.** Asked: "Approve the three bike lanes, eleven Restaurant Row jobs and four owners?", with the lists of `docs/gameplay/BIKE_LANES_AND_RESTAURANT_ROW_JOBS.md`, a recommendation of yes to all three, and "A yes covers uploading the owners' portraits too". Julie: **"yes i like those 4 you pickd"**.
    - **Confirmed in Julie's own words:** the four owners, Ms. Sterling (Fountain Coffee), Ms. Nakamura (Buttercup Bakery), Mr. Romano (Piazza Kitchen) and Mr. Marshall (WB Grill), and their portraits' upload.
    - **Confirmed next, in Julie's own words, "approve the bike lanes and the jobs":** the three bike lanes at 16, 18 and 19 and the eleven jobs at 18 and 19, with their pay and XP. Pay that comes out differently when a job is timed goes back to Julie first.
    - **Still to come:** what the owners and the other callers say.
