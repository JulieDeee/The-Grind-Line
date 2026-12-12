# Threads: the clothing catalog

Status:
- **Catalog approved** (2026-12-12): 15 pieces to buy, $1,125, plus the free Maplewood Professional
  Cap at level 10.
- **Three samples made, for your approval** (Phase 7.3, 2026-12-12): the Navy Baseball Cap, the
  Denim Jacket and the Everyday Runners. They are on sale now.
- The other 12 pieces show as **Coming soon**. They are made only after you approve the samples.

Everything below is configurable in `Config/Lifestyle` (the `CLOTHING` table): names, levels,
prices and designs.

## Rules for every piece

- **Your avatar stays yours.** Pieces are worn over your own avatar. Your face, skin, body, hair
  and your own accessories are never changed. While a Threads piece covers a slot, your own item
  in that slot is hidden; it comes back as soon as the piece comes off.
- **"My own avatar"** (in the Wardrobe) takes off everything from Threads in one tap and restores
  exactly what you had.
- **Cosmetic only:** no pay, XP, skill XP, reputation, Fitness, speed or star effect. That includes
  the running shoes.
- **Owned for good once bought.** Cash only, with a Bank line. No Robux pieces in Milestone 7.
- **Original designs made for the game.** No real brands. The only logos are Maplewood's own
  (Hartwell, Threads, Maplewood).
- **Everyone sees what you wear.** The server dresses your character.
- **The pieces never touch anything.** No collision, touch or query, and no weight. Movement,
  bikes and tools are unaffected.

## The catalog

| Piece | Group | Slot | Kind | Level | Price | Design | State |
|---|---|---|---|---|---|---|---|
| Baseball Cap | Headwear | Head | 3D | 2 | $25 | Navy six-panel cotton cap, curved brim | **Sample, on sale** |
| Sunglasses | Eyewear | Face | 3D | 2 | $30 | Tortoiseshell frames, smoked lenses | Coming soon |
| Classic T-Shirt | Tops | Shirt | flat | 2 | $35 | Cream crew-neck tee | Coming soon |
| Everyday Runners | Footwear | Feet | 3D | 2 | $45 | White with navy accents | **Sample, on sale** |
| Hi-Vis Work Vest | Workwear | Vest | 3D | 3 | $40 | Fluorescent yellow, silver reflective bands, over your top | Coming soon |
| Canvas Backpack | Back | Back | 3D | 4 | $50 | Waxed olive canvas, leather straps, brass buckles | Coming soon |
| Hartwell Work Shirt | Workwear | Shirt | flat | 4 | $60 | **Burgundy**, two chest pockets, stitched Hartwell patch | Coming soon |
| Knit Beanie | Headwear | Head | 3D | 5 | $35 | Rib-knit charcoal, turned-up cuff | Coming soon |
| Casual Hoodie | Tops | Shirt | flat | 5 | $75 | Dusty sage fleece | Coming soon |
| Performance Runners | Footwear | Feet | 3D | 5 | $85 | Charcoal with orange accents | Coming soon |
| Denim Jacket | Outerwear | Shirt | flat | 6 | $90 | Mid-blue trucker jacket, copper buttons, flap pockets, over a white tee | **Sample, on sale** |
| Classic Denim Jeans | Bottoms | Pants | flat | 6 | $85 | Medium-blue straight-leg | Coming soon |
| Wristwatch | Wrist | Wrist | 3D | 8 | $120 | Steel field watch, cream dial, brown leather strap | Coming soon |
| Leather Jacket | Outerwear | Shirt | flat | 10 | $200 | Dark brown, zip front, snap collar | Coming soon |
| Maplewood Elite Runners | Footwear | Feet | 3D | 10 | $150 | Forest green and white, subtle gold | Coming soon |
| Maplewood Professional Cap | Headwear | Head | 3D | 10 | given | Forest green, gold maple leaf | Not made yet |

**15 pieces to buy: $1,125.**

The Maplewood Professional Cap:
- given once, automatically, when a player reaches level 10, including players who are already
  there;
- never sold, never listed in Shopping and never shown as Coming soon;
- given only once it's made (it isn't yet; the full level 10 milestone is Phase 7.5).

**Running shoes:** all three pairs are cosmetic only and have no effect on speed, Fitness or the
Running Club. Each is one `Feet` piece, so future athletic collections can add more without new
code. None are planned in Milestone 7.

## Groups and slots

The Wardrobe shows these groups, in this order:
1. Headwear
2. Eyewear
3. Tops
4. Outerwear
5. Bottoms
6. Footwear
7. Back
8. Wrist
9. Workwear

New groups can be added to `Lifestyle.WARDROBE_GROUPS`.

**One piece per slot.** Wearing a second piece in the same slot replaces the first, and the
Wardrobe says "Replaces your …" before you tap. The slots are:
- **Head:** caps, beanies.
- **Face:** sunglasses.
- **Shirt:** T-shirts, hoodies, jackets and the work shirt (all flat art).
- **Vest:** the hi-vis vest.
- **Pants:** jeans.
- **Feet:** the runners.
- **Back:** the backpack.
- **Wrist:** the watch.

So a jacket and a T-shirt can't be worn together (see the limits below), but a cap, sunglasses, a
jacket, jeans, runners, a backpack and a watch can all be worn at once.

## How each kind is worn

- **3D pieces (cap, runners and later the sunglasses, vest, backpack and watch):**
  - Made with Studio's mesh generator, realistic like the furniture.
  - Each is sized to the body that wears it (the cap 1.1 × the head's width, each shoe 1.12 × the
    foot).
  - Each is held by the body's own attachment, the way Roblox attaches every accessory, so it
    follows the body at any size and through every animation.
- **Flat pieces (the jacket, and later the tee, hoodie, work shirt, leather jacket and jeans):**
  - Drawn on Roblox's classic shirt or pants template.
  - Each replaces your shirt or pants only while worn.

## The three samples (2026-12-12)

Screenshots are in the notes folder, `phase73-samples/`.

| Sample | Made from | Asset |
|---|---|---|
| Navy Baseball Cap | Studio's mesh generator (prompt "Navy baseball cap, plain…") | mesh 130623540901047, texture 127768033413020 |
| Everyday Runners | Studio's mesh generator (one white everyday runner with navy accents) | mesh 130502869989647, texture 72612805723497 |
| Denim Jacket | A shirt template drawn in code (C# through PowerShell) | image 99946595352237 |

Rejected along the way:
- a royal-blue cap with a red leaf (not navy);
- a runner with three side stripes (too close to a real brand).

**Body types checked in Studio (play):**
- the test player's own R15 avatar, which has thick hair with a built-in beanie, shades and a
  chain;
- R15 classic (all scales 1);
- R15 with Rthro proportions (height 1.05, width 0.9, head 0.95, proportion 1, body type 1);
- R15 slim (height 0.9, width 0.75);
- R6.

**What was checked:**
- Standing (front, side and back), running and riding the bike.
- No floating, on all five bodies: every cap sits on its head, and every shoe's sole is at the
  bottom of its foot.
- The pieces follow the body through the run cycle and the bike's seated pedalling. Nothing
  clips the bike.

## Limits (Roblox's, and what they mean here)

1. **Outerwear can't layer over a separate top.** A flat jacket and a flat tee both use the one
   shirt slot. That's why the Denim Jacket's art includes its own white tee. True layering needs
   Roblox's layered clothing, which needs cages authored in a 3D tool (Blender, which this project
   doesn't use).
2. **Layered (3D) clothing isn't used.** Jackets, hoodies and jeans are flat art, so they hug the
   body rather than hang. They look right on blocky and Rthro bodies, and flatter on very
   detailed avatars.
3. **The same shoe is on both feet.** The generator makes one shoe and Roblox can't mirror a mesh,
   so the left foot wears a copy of the right. On a symmetrical runner this is hard to notice.
4. **R6 has no feet.** On R6 the runners sit at the bottom of each leg.
5. **Big hair can swallow a cap.** Hair is never hidden, so on avatars with very full hair or a
   built-in hat (the test avatar), the cap sinks in and mostly the brim shows. On ordinary hair it
   sits correctly. **Your choice:** keep it this way, or add an optional "Hide my hair under hats"
   switch (off by default; hair comes back when the hat comes off).
6. **Your own hat, top and shoes are hidden while covered.** Wearing the cap hides your own hat
   accessory; the jacket hides your own layered top; the runners hide your own shoes. All come
   back on Take off or "My own avatar". Other accessories (hair, glasses, chains) are never
   touched.
7. **Roblox's accessory scaling is switched off for these pieces.** They're already sized to the
   body. Without this, Roblox shrank the cap again inside an Rthro head; this was found and fixed in
   testing.
