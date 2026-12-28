# The certificate for passing a course (2026-12-28)

Julie passed the forklift course on the live game, liked it, and was disappointed to get one sentence and no certificate of
completion. Julie makes the picture in OpenArt; the game writes the words on it, so each player's own name is there.

**File:** `ForkliftCertificate.png` in `assets/Certificates/`. **Size:** landscape 3:2, 1536 x 1024. **No words in the picture.**
The upload needs Julie's yes, as always. The folder stays out of git, like the other art folders.

## The prompt

> A blank formal certificate of completion, seen straight on and flat, filling the whole image edge to edge, landscape 3:2.
> Thick warm ivory paper with a faint natural texture. An elegant engraved border all the way round in deep navy blue with a
> thin polished gold line inside it and small gold ornaments in the four corners. At the bottom center, a round embossed gold
> foil seal with a scalloped edge and two short navy ribbons; inside the seal, a small raised side view of a warehouse
> forklift. Everything else inside the border is completely empty plain ivory paper: the top, the middle, the bottom left and
> the bottom right are blank. Realistic, high quality print, soft even light. No text, no letters, no numbers, no signature,
> no lines to write on, no logo, no watermark, no hands, no table, no frame, no shadow around the paper.

For a later course, change "a warehouse forklift" to that course's vehicle and keep the rest, so they make a set.

## The picture is in (2026-12-28)

Julie made it: `assets/Certificates/ForkliftCertificate.png`, 1248 x 832, sha1 c0cd957f8b15 (the second one, with the border whole under the ribbons). Checked: no words or marks in it, and the space
for the words is empty. **Uploaded with Julie's yes (2026-12-28): Image `rbxassetid://106610794590234`.** Where the words can go, as shares of the picture's width and height:

- Free paper inside the gold line: x 0.10 to 0.90, y 0.09 to 0.63 (the seal starts at y 0.655).
- Beside the seal: x 0.10 to 0.40 on the left and 0.60 to 0.90 on the right, y 0.70 to 0.84.

## What the game writes on it

| Where | Words |
|---|---|
| Top | Certificate of Completion |
| Under it | Transportation & Logistics Academy |
| Middle, the largest | the player's display name |
| Under the name | Certified Forklift Operator |
| Bottom left | the day it was earned |
| Bottom right | Mrs. Ingram, T&L Academy (she's its facilities manager and a former driving instructor) |

## Where it shows

1. **When the third stage is passed,** in place of the one sentence: the certificate, "+250 XP" under it, and one button to close it.
2. **In Skills, on the Career tab:** tap the credential to see it again, any time.
3. **Players who passed before this** (Julie) get it too: the save already holds the credential and its day. They see it once when they
   next come in, with no XP a second time.

**Not on the wall at home** (Julie, 2026-12-28: "No"). It lives in Skills only.

## How the game sends it (Gameplay, 2026-12-28, branch `gameplay/certificate`)

- **Any course in `Config/Training`** has its own `certificate = { school, signed, picture }`. The
  forklift course's `picture` is the uploaded one. A later course's stays empty until Julie's yes to its upload, and is drawn on plain paper.
- **`TrainingUpdate`'s view has `certificate` while one is still to be shown:** `{ xp = 250 }` when the player has just passed, and `{}` for one who
  passed on an earlier visit. The day is `earnedAt` and the title is `credential`, as before. The one sentence is gone.
- **The player's screen answers `TrainingAction("Seen", course id)`** once it has been up. Until then it's sent again on joining, so a
  certificate that never got to the screen isn't lost.
- **It isn't sent while the player is on the course again,** so nothing comes up in front of someone who's driving.
- **The server's part and the screen's go in together.** With only the server's, a player who passes would see nothing until the screen's is in.
- **What's saved:** one new part, `CertificatesSeen = { [course id] = true }`. It starts empty, for old saves too, and nothing that's saved today is
  changed or moved. The credential and its day stay where they are. If the new part were ever lost, the certificate would come up once more, and
  nothing else would happen: the XP goes with the credential, never with the certificate.
