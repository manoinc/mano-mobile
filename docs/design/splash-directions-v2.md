# Splash directions, round two

Round one is in [splash-directions.md](splash-directions.md). The founders liked
**01 La puerta**, **02 El arco que sube** and **05 Toc, toc** most, and asked for
morphs, illustration and bolder ideas. These 30 directions (13–42) build on that.
Compare them in Widgetbook under **Splash directions v2**.

## Research (Mobbin)

The four references the founders named:

| App | What it does | What we take |
|---|---|---|
| OpenTable | [A small dot beside a ring, white on red](https://mobbin.com/screens/71e13697-d738-46b3-ad96-92c821d73088) | A mark built from simple geometry that can move: dot to ring, dot to `m` |
| How We Feel | [Logo on black](https://mobbin.com/screens/b3a3b1c9-3f0f-451d-b6a1-b54c45cb9509), [a field of emotion circles with one shape morphing among them](https://mobbin.com/screens/f3d4ac4b-d7f7-4e60-8453-24c3124db4a5), [a breathing dotted sphere](https://mobbin.com/screens/9a514f35-5a21-46a4-9b0b-1a56b4cf1022) | Shape morphs, particles, a serif-free but editorial calm |
| TheFork | [Wordmark on full-bleed green](https://mobbin.com/screens/56204e38-4afd-4064-930f-a9de544b7423), then [a flat illustrated scene with a bold swoosh](https://mobbin.com/screens/241a59fc-4c35-4040-9c09-7066c8a85a69) | Flat, characterful illustration in two or three brand tones |
| Airbnb | [An isometric home cut open](https://mobbin.com/screens/2b784b4c-ebab-4d6d-9817-533150f028b2), [3D object icons for services](https://mobbin.com/screens/21b27e85-88d7-47ba-b57c-24333984eb8b) | The home as the hero; objects that stand for a service |

## Rules every direction keeps

- Same contract as `ManoOpening`: `child`, `animate`, `ready`, `descriptor`, `onFirstFrame`.
  Build on `OpeningStage` (`openings/arco/opening_stage.dart`), so the app is built from frame one,
  the arrival waits for `ready`, a tap skips it, and reduced motion fades a still.
- Frame one is the native launch screen: the white `m` on flame, centred. Start there or fade
  from it inside 120 ms.
- About 1.0–1.6 s in total. Colours only from `context.palette`, and motion tokens from `ManoMotion`.
- Art is Dart, never an image file: `CustomPainter`, generated logo paths, and flat shapes in
  flame, clay, ink, sand and stone. Illustrations are flat and geometric, TheFork-style, never photos
  (mano_ui ships no images).
- *Profesionales*: when `descriptor` is set, it shows under or after the mark, as round one does.
- Morphs interpolate between paths with the same number of points (resample both outlines), never cross-fade two shapes.

## A. The door, continued (from La puerta)

13. **La puerta se vuelve casa.** The `m`'s door counter grows a roof: it morphs into a house outline, the house's door opens, and the camera goes through it into the app.
14. **La llave.** A key slides into the door counter and turns a quarter. The `m` unlocks: its legs part like double doors and reveal the app.
15. **Puerta en perspectiva.** The door inside the `m` swings open in 3D (a perspective `rotateY`), with a soft shadow on its far side. Behind it is the app.
16. **La mirilla.** A small circle in the door shows a blurred, scaled-down app, like a peephole. The circle grows until the app fills the screen.
17. **Luz por la rendija.** The door cracks open and warm sand light spills out as a widening wedge across the flame. The wedge becomes the app.

## B. The arch, continued (from El arco que sube)

18. **Arcos apilados.** Three concentric arches in clay, flame and sand rise from the bottom one after another, like How We Feel's rings. The innermost becomes the `m`'s door.
19. **Del arco al pin.** The arch rises, pinches at the bottom into a map pin, and drops. On landing it sends a ripple that opens the app. Says "service at your address".
20. **El puente.** Two half-arches rise from either side and meet in the middle. The joined shape morphs into the `m`.
21. **Amanecer.** The arch rises like a sun over a line of flat rooftops. The sky turns from flame to sand and becomes the app.
22. **Arco elástico.** The arch rises with a spring overshoot, squashes into the `m`, then stretches flat into a bar that slides up and off with the app.

## C. The knock, continued (from Toc, toc)

23. **Toc con ondas.** Two knocks, each sending concentric rings of dots outward (How We Feel's dot field). The second wave clears the flame.
24. **El martillo.** A flat hammer taps twice on the `m`. Each tap settles one leg into place, and the third tap opens the door.
25. **Llave inglesa.** A wrench grips the door counter as if it were a nut and turns it. Each turn shrinks the flame until the app shows.
26. **Rebote.** The `m` drops in from above and bounces three times with squash and stretch. On the last landing the floor gives way into the app.
27. **La mano que saluda.** A flat illustrated hand knocks twice, opens its palm and waves. The fingers morph into the `m`'s humps, which then open like the door.

## D. Morphs (OpenTable, How We Feel)

28. **Del punto a la m.** One white dot grows, splits into two, and the pair stretches into the `m`'s humps. Then the door opens.
29. **Oficio tras oficio.** One outline morphs through trade icons: brush roller, then wrench, then drop, then plug, then the `m`. Each takes 150 ms.
30. **Burbujas.** A packed field of circles in brand tones; the centre one morphs into the `m` while the rest fall away like How We Feel's emotion grid.
31. **La gota.** A blob of flame wobbles like liquid (metaball) and settles into the `m`, then drains into the door.
32. **Origami.** A square of paper folds and unfolds in planes (fake 3D with skew and shading) until its creases form the `m`.

## E. Illustration (TheFork, Airbnb)

33. **La cuadra.** A flat street of four or five houses slides in. One door lights up, and the camera pushes into it.
34. **Casa por dentro.** An isometric house cut open, Airbnb-style. Rooms pop in one by one, each with a tiny tool. The front wall closes into the `m`.
35. **Caja de herramientas.** A toolbox lid flips open and tools pop out in an arc, then line up into the `m`'s outline.
36. **Ventanas encendidas.** A building at dusk in ink and clay; windows light up one by one, each a small service glyph, until the facade glows flame and becomes the app.
37. **El rodillo.** A paint roller rolls across the screen. Where it passes, flame turns into the app, and the `m` is left as the last stripe.

## F. Type and texture (How We Feel, Airbnb restraint)

38. **Palabra por palabra.** Trade words flick past in the centre (plomero, electricista, pintora, cerrajero, aseo), then land on the wordmark.
39. **Hola, vecino.** "Hola" types on letter by letter in Poppins, and the `o` morphs into the `m`'s door.
40. **Hecho a mano.** The wordmark draws itself as one continuous stroke (path metrics), like a signature, then fills.
41. **Respiro.** A dotted sphere breathes in and out once (How We Feel's breathing screen). On the out-breath its dots condense into the `m`.
42. **El mapa.** Thin street lines draw across the flame. A pin drops on one corner, and its ripple opens the app.
