# Future property development backlog

Decisions and designs saved for when players can buy private property (later levels, Westbridge
and Cedarbrook). Nothing here is built. The roadmap's housing plan
([MASTER_DEVELOPMENT_ROADMAP.md](MASTER_DEVELOPMENT_ROADMAP.md), "Where the player lives") still
needs its own approved plan; these entries feed into it.

## Home invitations and visits (deferred 2026-12-13, from Milestone 8)

**Decision (your words, 2026-12-13):**
- Defer home invitations and visits until players can purchase private residential properties.
- Maplewood's starter apartment stays a personal space for furniture and decoration customization
  only.
- Don't build apartment instancing, guest furniture rendering or visitor isolation for it.
- Home invitations become **a benefit of owning private property**: another reason to upgrade.
- The general invitation system (Milestone 8's InviteService) is kept and gets a `Visit` kind then.

**The design worked out in planning** (Milestone 8 plan as first written, commit db22213), kept
for the property plan:
- **What a guest's screen gets:** a public home view only. That is the home id, the item id in each
  spot and decoration place, and the host's display name. No cash, inventory, storage, purchase
  history or prices.
- **Visitors can't change anything:**
  - every home remote acts only on the sender's own save;
  - visit state lives on the server.
- **Limits:** up to 4 guests per host; one visit at a time per guest; no visits during a job. Visits
  are never saved.
- **Ending a visit:**
  - the guest leaves, walks out, or takes a job or event;
  - the host ends it for everyone, or asks one guest to leave;
  - the host leaves the home or the server.
- **API to keep:** `VisitService` (`invite`, `begin`, `end`, `guestsOf`, `hostOf`), keyed by (host
  user id, home id), with an **access policy per home kind**:

| Home kind | Physical model | Access policy |
|---|---|---|
| Individually owned apartment unit or house | One lot per owner per server, assigned on join | The door opens for the owner and their current guests |
| Luxury estate, private party venue | A reserved server (TeleportService, ReservedServerId) holding one home | Entry only by invitation, the whole party teleported together (Party API) |
| Commercial property (a player's shop or office) | A lot like a house | Public opening hours; staff and partners by role |

- **Achievements to add with it** (Community category): First Guest (hosted a visit), Good Host
  (10 guests welcomed), Visitor (visited a home). Saved statistics: `Stats.GuestsHosted`,
  `Stats.HomesVisited`.
- **Profiles:** Milestone 8's profile already shows the home's name and number of pieces; it never
  shows the layout. An **Invite to my home** button joins the profile when the player owns
  property.
- **Safety:** the same invitation controls as Milestone 8 ("Who can invite me", Roblox's block list,
  silent declines, cooldowns, never during work), plus the host's **End visit** and **Ask to
  leave**.

**Why not the shared apartment:** all players share one physical studio (Studio1A), and each screen
draws its own player's furniture. Visits there would need a guest's screen to draw the host's
layout while an uninvited third player sees a different room. That works, but it adds systems to a
starter space you want kept personal.
