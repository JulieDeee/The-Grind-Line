# Glass-front homes: whose interior is seen

**State:** a proposal from Interior Design for Julie, through Executive Development, 2026-12-19.
Nothing is built. It follows Julie's decision 1 in
[SWAPPABLE_INTERIOR_STANDARD.md](SWAPPABLE_INTERIOR_STANDARD.md) (section 7) and uses that
standard's names.

**Picture:** [34 · Glass-front homes](westbridge/34-glass-front-interiors.svg) shows the four
decisions (section 8), one panel each, and what a passer-by's screen draws by distance (section 4).

## The question

Every player owns their home for good, at its real address, and the game runs many servers at once.
So several players can own the same address, and two or more of them can be on the same server.

A standard home is easy: each owner sees their own interior, and everyone else sees the blinds. A
home with floor-to-ceiling windows has no blinds to hide behind. Julie's rule is that players
looking in see a real owner's furniture, decorations, finishes and kit, never a generic stand-in.

So when several owners of a glass-front address are on one server, whose interior does everyone else
see?

## The answer in short

- **One owner is shown at a time.** The owner who is at home comes first. If no owner is at home,
  the last one shown stays, so the home doesn't change while they're out. If no owner of the
  address is on the server at all, the curtains are drawn and the lights are off.
- **Owners and their guests always see their own household's interior**, whoever is shown to the
  street.
- **Inside a home, each screen shows only the people of the household it draws.** Nobody is seen
  standing in another owner's sofa.
- **Passers-by get a lighter version:** only the rooms behind the glass, in two steps by distance,
  and only for the nearest homes.
- **Nothing generic, ever.** What players see through the glass is always a real owner's real
  interior, or drawn curtains.

## 1. Who is shown

For each glass-front address, the server picks one owner who is on the server: the **shown owner**.

1. If an owner of the address is **at home** (inside the home or on its own garden, terrace or
   balcony), they're shown.
2. If several are at home, the one who came home first is shown.
3. If none is at home, **the last owner shown stays shown** for as long as they're on the server.
   Going to work doesn't change the house.
4. If nobody has been shown yet, or the last one left the server, the owner who has been on the
   server longest is shown.
5. If no owner of the address is on the server, **nobody is shown**. Passers-by see the home's
   curtains drawn and its lights off.

So the shown owner changes only when an owner comes home to an empty house, or the shown owner
leaves the server. When it changes, the rooms behind the glass fade from one interior to the other.

## 2. What each player sees

| Player | Inside the home | Looking in through the glass |
|---|---|---|
| **An owner** | Their own interior, always | Their own interior, always |
| **An owner's guest** | The host's interior, for the visit | The host's interior, for the visit |
| **Everyone else** | Can't come in: the door opens only for owners and their guests | The shown owner's rooms behind the glass, or drawn curtains if nobody is shown |

A standard home works the same way, except that everyone else sees the blinds.

## 3. People inside

Two owners of one address can be inside the same walls at once, each with their own furniture. The
walls are shared and the furniture never collides, so each household moves freely. But a screen
drawing one household's furniture mustn't show the other household's people walking through it.

So **inside a home's walls, each screen shows only the people of the household it draws**: that
owner and their guests.
- A passer-by sees the shown owner and their guests behind the glass, and nobody else.
- Each owner sees their own household and not the other's.
- Outside the home, everyone sees everyone, as now.

Only that one screen hides a character, along with its name tag and chat bubble. Nothing changes
for the player themself. The same rule keeps a standard home right when two of its owners are in at
once.

## 4. Loading by distance

A passer-by's screen draws only **the rooms behind the glass**. The frame marks those windows
(`showsInside`), so back rooms, bathrooms and any room without a glass front are never drawn for
passers-by.

| Distance from the glass | What the passer-by's screen draws |
|---|---|
| **Near**, within about 40 studs | Those rooms in full: walls and floors, the kitchen, every piece of furniture and decoration, and lamp shades that glow |
| **Far**, 40 to about 150 | The same rooms' walls and floors, the kitchen run, and the big pieces only (sofa, bed, TV, dining table, armchair, bookshelf). No decorations or small pieces. A warm glow on the window instead of lights |
| **Beyond 150** | Nothing. The glass is tinted warm if someone is shown, dark if nobody is |

- Each step is cleared a little further out than it's drawn (about 55 and 170), so walking along
  the edge doesn't make it flicker.
- **At most three other homes are drawn on a screen at once**, the nearest ones, and at most one
  of them near.
- **Limits for each home drawn for a passer-by:** near, the standard's room budget (section 4) for
  the rooms behind the glass and at most 2 lights; far, at most 40 parts, no lights and 30,000
  triangles.
- **The rule that decides is the standard's:** a street view with glass fronts must read no more
  than the busiest outdoor view Residential measures. If it reads more, the passer-by's version is
  cut down, never the shell, the town or the trees' shadows.

## 5. Optimised pieces

- Every piece already keeps to the standard's limits: at most 10,000 triangles for the big ones and
  4,000 for the rest, textures 1024 and 512, and one shared mesh for a repeated piece.
- Pieces use Roblox's automatic detail, so a far piece draws fewer triangles on its own.
- The far step leaves out small pieces and decorations entirely, and its glow is a material, not a
  light.
- A separate low-detail copy of the big pieces is made only if measuring the first glass-front home
  shows it's needed.

## 6. What's sent, and privacy

- **A passer-by's screen gets the public view** of the shown owner's rooms behind the glass, and
  nothing more: the home's look, those rooms' finishes, and the item in each of their spots and
  decoration places. No back rooms, cash, storage, receipts, prices or name.
- **A guest's screen gets the host's public view** of the whole home, with the host's display name.
- **It's sent only when a player comes within about 150 studs** of a glass-front home. When the
  shown owner moves a piece or applies a kit, the change goes to the players nearby, at most once
  every few seconds.
- **A kit preview is never sent.** Passers-by and guests go on seeing the saved interior.
- **Nothing is read from other servers.** The shown owner is always on this server, so their save
  is already loaded. The public view is about 3 KB at most.
- **Nothing goes on the Player's attributes.** Who is at home, the shown owner and the guests stay
  in the server's memory, and reach screens in messages. A well-used save already fills the
  Player's 1,024 bytes of attributes (QA and T&L, 2026-12-19), so nothing is added there unless
  Gameplay makes room. The home's own attributes stay well under the standard's 512 bytes, and
  none is written in the middle of a change of shown owner.
- **Owners are told before they buy:** a glass-front home in the shop says that its furniture can
  be seen from the street.

## 7. Who builds what (Executive Development assigns)

| Who | What |
|---|---|
| **Residential** | Marks glass-front homes (`GlassFront`) and their windows (`showsInside`) in the shell and `Config/HomePlans`. Gives each glass-front home clear glass and shell curtains for "nobody home" |
| **Gameplay** | The server's part: who is at home, the shown owner of each glass-front address on the server, sending public views to players nearby, and the guests (with the visit feature) |
| **Interior Design** | The drawing: the near and far steps, the limits, the glow and tint, hiding other households' people inside homes, and measuring all of it on a phone |
| **Department 12** | The Home app's "Draw the curtains" button (decision 3), and the shop's notice for glass-front homes |

The first glass-front home is measured on its own (parts, triangles, draw calls, memory, the phone)
before any other is built, as the standard does for every home type.

## 8. Decisions for Julie

| # | Decision | Recommendation | Why |
|---|---|---|---|
| 1 | **Who is shown:** the owner at home first; then the last one shown, while they're on the server; then the owner on the server longest (section 1). With it, each screen shows inside a home only the household it draws (section 3) | Approve | The home shows whoever actually lives there right now, and it changes only at a door. Hiding the other household is what stops people appearing inside someone else's furniture. The simpler choice, "always the owner on the server longest", would show a home whose owner is across town while another owner is at home |
| 2 | **No owner of the address on the server:** curtains drawn, lights off | Approve | It never shows generic furniture and never shows a player who isn't there. The other choice, showing the last owner's interior from another server, needs a shared store for each address and shows someone who isn't in the game with you. It could come later |
| 3 | **The shown owner can draw their curtains** from the Home app. Passers-by then see that owner's own curtains, not the room | Approve | It's their real window treatment, not a stand-in, and it gives owners of glass-front homes a way to be private |
| 4 | **The flats' glazed balcony doors keep their blind**, so the flats stay standard homes | Approve | The door is floor-to-ceiling glass but only 3.6 wide, on an upper floor, with its own blind already. Glass fronts are for homes designed around them |

None of the 35 approved Westbridge homes has floor-to-ceiling windows, so this applies to the homes
designed with glass fronts later.
