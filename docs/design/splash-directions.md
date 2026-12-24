# Splash directions

**Status: direction 1, *La puerta*, is built and waiting for the founders' visual
approval.** The others are here so the choice can be reopened without starting over.

![La puerta, requester](../assets/images/splash-requester.gif){ width="240" }
![La puerta, provider](../assets/images/splash-provider.gif){ width="240" }

## What every direction has to respect

- **Under 1.6 s, and never a wait of its own.** The app builds underneath from the
  first frame. If the session is ready the splash only costs its own length, and a
  tap skips the rest. If it is not ready, the splash holds on a still frame.
- **The first frame is a still the phone draws.** Android 12+ and iOS both show a
  static launch screen before Flutter exists, so frame one has to be drawable as one
  centred image on one flat colour.
- **iOS cannot know the in-app theme.** The launch screen only follows the phone's
  own dark mode, and Mano's switch is independent of it. Any ground that changes
  between light and dark will flash for somebody. A ground that is the same in both
  never does.
- **Reduced motion** gets the finished lockup and a short fade, with no movement.
- **Brand rules:** flame is the one hot colour, white goes on flame, the logo is drawn
  in Dart, and letters are never stretched or recoloured one by one.

People see this several times a day, so the budget goes on one idea, told once.

## Research (Mobbin)

Mobbin serves stills, so timings below are ours, not measurements of these apps.

| App | What we saw | Borrow | Avoid |
|---|---|---|---|
| Uber | [Wordmark on black](https://mobbin.com/screens/f0b13f94-cc44-46e0-b3e3-bdcd66588fc8), then [its stems stretched to full height](https://mobbin.com/screens/df193ecc-5ca5-4272-9ea3-0183d438f300) as the word breaks up | The logo's own geometry becomes the transition into the app | Black, which is not ours |
| Wise | [Dark mark on full-bleed green](https://mobbin.com/screens/62b73921-ee40-482a-baed-b307367f6e05); [an arch rising from the bottom edge](https://mobbin.com/screens/4065200d-eb17-45c9-bd5e-ea2163073636) under the same mark | One brand colour edge to edge; an arch as a moving shape | A second accent colour |
| Cash App | [App-icon tile centred on green](https://mobbin.com/screens/291ea7de-9fcd-42e0-bd31-b6a67a813638) | Icon and splash read as the same object | A tile inside a screen of its own colour |
| Airbnb | [The Bélo alone on white](https://mobbin.com/screens/2fccbb33-1a7d-4c7b-8827-e7d9bb017e82) | Restraint: one mark and nothing else | Nothing to remember it by |
| Taskrabbit | [Dim rabbit on dark green](https://mobbin.com/screens/35d8a3cc-324b-4a81-b27c-f1c87093b12f), then [bright on mid green with "Welcome"](https://mobbin.com/screens/fe9bf0bd-2520-4b6b-a792-daf40c02ab29) | The ground lighting up behind a still mark | Copy nobody has time to read |
| Thumbtack | [Wordmark](https://mobbin.com/screens/17fdd0c6-1375-457e-a1d1-d29f108d7480) and [round mark](https://mobbin.com/screens/d1e1def9-e8ff-4dfe-bdaa-aa5269efb06d), each on white | A tool hidden in a letter (the T is a tack) | Two unrelated stills |
| Angi | [Coral wordmark on white](https://mobbin.com/screens/982ba158-cda6-4ca2-9d35-91405f7ca6d3) | The word alone is enough | Static, and white flashes in dark mode |
| Urban Company | [Tile and two-line lockup on black](https://mobbin.com/screens/ace6698e-6636-47e2-9ccc-4fe1d2516e10) | Mark plus a second line, which suits *Profesionales* | [Dots on white](https://mobbin.com/screens/0100aeb1-05c2-4a28-b4ce-4017f79a5086) after the splash |
| Nubank ("Nu") | Not found: four searches ("Nu splash screen", "Nubank onboarding", "Nubank purple opening screen", "Nu banking app welcome") returned nothing or other apps | | |
| GetNinjas | Not found: three searches (splash, onboarding, "home services Brazil") returned other apps | | |

The pattern: competitors show a **still logo**. Only Uber turns the logo into the way
in, and that is the gap worth taking.

## The ranking

| # | Direction | Effort | Risk | Why it sits here |
|---|---|---|---|---|
| **1** | **La puerta** | M | Low | The idea is already in the logo, and it cannot flash |
| 2 | El arco que sube | M | Low | Strong shape, less meaning |
| 3 | Se prende la luz | S | Low | Cheapest that still feels alive |
| 4 | De la esquina | S | Medium | What the app did before; white ground flashes |
| 5 | Toc, toc | S | Medium | Charming once, tiring by Friday |
| 6 | Cortina | S | Low | Clean but generic |
| 7 | Bloque a bloque | M | Medium | Tells "we build", slow to read |
| 8 | La fachada | L | Medium | Lovely, but a scene rather than a logo |
| 9 | Trazo | L | High | The artwork has no strokes to draw |
| 10 | El timbre | M | Medium | Asks for haptics and sound to land |
| 11 | Baldosas | L | High | Many layers on the slowest phones |
| 12 | Mano a mano | L | High | Two marks at once muddies the logo |

## 1. La puerta (recommended)

The `m` is a small building: an arch, and under it a separate block that reads as a
**door**. The splash holds the `m`, spells *mano*, and then the camera walks through
that door into the app. For a company whose work begins when somebody opens their front
door, the logo already says it; this only lets it move.

| Time | Beat |
|---|---|
| 0–115 ms | White `m` on flame, exactly as the phone drew it |
| 115–570 ms | `a`, `n`, `o` rise in turn (`ManoMotion.entrance`) while the word slides to centre |
| 570–715 ms | The word rests, long enough to read |
| 715–1150 ms | The camera goes through the door (`ManoMotion.travel`); the app is behind it, settling from 94% to full size |

- **Assets:** `ManoWordmark`'s glyphs, plus the door contour the logo generator now
  emits. Ground is `palette.flame`, mark is white, the app's own page is behind.
- **Requester / provider:** the same film. The provider adds one line, *Profesionales*,
  rising under the word after the last letter and gone before the camera moves far.
- **Reference:** Uber's stems stretching into the next screen.
- **Effort M, risk low.** One painter, no layers. Flame is the ground in both themes, so
  the native frame matches in light, dark and every mix of phone and app setting.

## 2. El arco que sube

A paper-coloured arch, the shoulder of the `m`, rises from the bottom edge and carries
the app up with it until flame is gone. The mark stays still while the ground changes.

- **Beats:** 0–150 ms `m` on flame · 150–550 ms letters · 550–1100 ms arch climbs and
  the word crosses from white to flame where it passes · 1100–1250 ms word fades.
- **Assets:** `ManoArchMotif` geometry, `ManoWordmark`, flame and paper.
- **Requester / provider:** one arch for the requester; two staggered arches, 60 ms
  apart, for the provider.
- **Reference:** Wise's arch rising under its mark.
- **Effort M, risk low.** Needs a two-colour clip on the word.

## 3. Se prende la luz

The house is dark, then somebody is home. The `m` begins dim on ink and the ground warms
to flame as the mark turns white, like a lamp switched on in a window.

- **Beats:** 0–120 ms dim mark · 120–420 ms ground and mark light up · 420–800 ms
  letters · 800–1000 ms fade to the app.
- **Assets:** `ManoWordmark`, ink to flame.
- **Requester / provider:** the requester ends on flame; the provider keeps ink and
  lights only the mark.
- **Reference:** Taskrabbit's dim-to-bright rabbit.
- **Effort S, risk low.** Opens on a dark screen, which is not how the brand feels.

## 4. De la esquina

The previous opening, polished: flame `m` on the page, letters rise, and the word travels
to the top-left corner, where the welcome screen draws its own.

- **Beats:** 0–230 ms hold · 230–715 ms letters · 715–1150 ms travel, app fades up.
- **Assets:** `ManoWordmark`, `ManoLockup`, paper.
- **Requester / provider:** identical.
- **Reference:** Airbnb's quiet mark on white.
- **Effort S, risk medium.** It only lands on the welcome screen; signed-in people see a
  logo fly to a corner that has none. The page colour also flashes when phone and app
  disagree about dark mode.

## 5. Toc, toc

Somebody is at the door. The door block knocks twice, a few pixels each, then drops away
and the app is behind it.

- **Beats:** 0–150 ms hold · 150–270 ms knock · 330–450 ms knock · 550–1000 ms door opens.
- **Assets:** the door contour, `ManoMonogram`, flame.
- **Requester / provider:** the requester hears the knock; the provider does the knocking
  (the whole `m` moves, not the door).
- **Reference:** Thumbtack hiding a tool in its T.
- **Effort S, risk medium.** A joke has to survive the fifth cold start of the day.

## 6. Cortina

Flame lifts off the screen like a shop shutter in the morning, taking the word with it.

- **Beats:** 0–120 ms hold · 120–500 ms letters · 600–950 ms shutter lifts.
- **Assets:** `ManoWordmark`, flame.
- **Requester / provider:** the requester's lifts; the provider's opens from the middle.
- **Reference:** Cash App's single colour, edge to edge.
- **Effort S, risk low.** Works, and could be anybody's.

## 7. Bloque a bloque

The word is built the way work is: arch first, door set into it, then each letter lowered
into place on one baseline.

- **Beats:** 0–120 ms `m` · 120–260 ms door seats · 260–900 ms letters land, 90 ms apart ·
  1000–1300 ms fade.
- **Assets:** glyph paths and the door contour, clay for the baseline.
- **Requester / provider:** the provider's baseline stays on as a rule under
  *Profesionales*.
- **Reference:** Thumbtack's tool-in-a-letter.
- **Effort M, risk medium.** The door has to vanish first, so frame two undoes frame one.

## 8. La fachada

The camera pulls back from the `m` and it turns out to be one house on a street of
arches in sand and stone; then the street slides down and the app is above it.

- **Beats:** 0–150 ms hold · 150–800 ms pull back · 800–1400 ms street leaves.
- **Assets:** `ManoArchMotif` repeated, sand, stone, clay, one flame house.
- **Requester / provider:** the requester's street has one lit door; the provider's has
  several, one per client.
- **Reference:** Angi's [intro](https://mobbin.com/screens/e9f8031a-f41d-4868-bc86-b1573a82bdeb), with big flat shapes as scenery.
- **Effort L, risk medium.** An illustration, and close to the full budget.

## 9. Trazo

A single line draws the arch, then the door, as if sketched on site, and fills in.

- **Beats:** 0–700 ms line draws · 700–900 ms fill · 900–1250 ms letters and fade.
- **Assets:** `ManoMonogram` outline, flame on paper.
- **Requester / provider:** the provider's line leaves dimension ticks, like a plan.
- **Reference:** Taskrabbit's single-line rabbit.
- **Effort L, risk high.** Our paths are filled shapes with no centre line, and the
  native frame would have to be an empty screen.

## 10. El timbre

Two soft rings leave the door like a doorbell; the second one opens onto the app.

- **Beats:** 0–120 ms hold · 120–520 ms first ring · 420–1000 ms second ring reveals.
- **Assets:** `ManoMonogram`, flame, white rings.
- **Requester / provider:** rings go out for the requester and come in for the provider.
- **Reference:** Urban Company's [location pin](https://mobbin.com/screens/04badc3c-2c76-4cad-b428-ec44d8d85425) right after launch.
- **Effort M, risk medium.** Without haptics or sound it reads as a radar.

## 11. Baldosas

The flame ground is a tiled floor. Tiles turn over in a wave from the `m` outwards and
each shows its piece of the app.

- **Beats:** 0–150 ms hold · 150–550 ms letters · 600–1300 ms wave.
- **Assets:** `ManoWordmark`, flame, clay on the tile backs.
- **Requester / provider:** the wave starts at the centre or at the bottom edge.
- **Reference:** Cash App's tile on its own colour.
- **Effort L, risk high.** Dozens of clipped copies of the first screen while it is
  still building.

## 12. Mano a mano

Two `m`s, one white and one clay, come in from the sides and meet as one: the person who
needs help and the person who brings it.

- **Beats:** 0–350 ms approach · 350–550 ms join · 550–950 ms letters · 950–1300 ms fade.
- **Assets:** `ManoMonogram` twice, flame, clay.
- **Requester / provider:** the colour that ends up on top changes.
- **Reference:** Urban Company's two-part lockup.
- **Effort L, risk high.** The launch frame cannot hold two moving marks, and overlapping
  logos break the no-effects rule.

## How La puerta is built

| Piece | Where |
|---|---|
| Timing, the hand-off, skipping, reduced motion | `ManoOpening` (`mano_ui/lib/src/brand/mano_opening.dart`) |
| The camera and the drawing | `ManoDoorway` (`mano_ui/lib/src/brand/mano_doorway.dart`) |
| The door's outline | `manoWordmarkDoor()`, from `tools/generate_logo_paths.dart` |
| The native still | `apps/<app>/assets/brand/splash*.png` and `flutter_native_splash.yaml` |

The first Flutter frame and the native still are the same drawing at the same size: the
wordmark's `m`, 64 dp high, white, centred on flame. `test/native_splash_test.dart` in
each app fails if the image, the colour or the size drifts. To redraw the still, see
[Logo](../brand/logo.md#changing-the-logo).
