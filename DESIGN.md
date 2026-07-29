# Dead Signal: Signal Shift design

## Primary arcade pillars

1. **Physical before verbal:** the main loop is movement, pickup, processing, carrying, and delivery—not reading or menu deduction.
2. **One universal action:** the same button picks up, drops, works a station, and dispatches.
3. **Visible recipes:** every ticket shows a package shape/color, two workstation icons, and a draining time bar.
4. **Short solo chaos:** a 100-second daily shift overlaps orders and periodically disables one workstation.
5. **Mobile parity:** keyboard and fixed virtual joystick provide continuous movement; the large action button supports press-and-hold work.
6. **Direct guidance:** one order is visibly active, and an arrow, numbered target ring, station label, objective banner, and action-button verb all identify the next step.

## Primary loop

Pick matching package → carry to first ticket icon → hold action until processed → carry to second icon → hold → dispatch → build combo → manage the next overlapping ticket.

## Concept

The player is the only operator on the night shift at a paranormal dispatch depot. Three classes of unstable package arrive:

- Echo tape: scan → tune → send.
- Root specimen: scan → seal → send.
- Borrowed relic: tune → seal → send.

The normal shift is a seeded daily challenge. Calm Practice extends ticket and round timers and disables workstation surges.

## Legacy archive

The earlier headquarters → incident → deduction loop remains reachable as **Archive** from the main menu, but it is no longer the primary game.

## Content

- Locations: roadside motel, small farm/barn, radio maintenance station.
- Anomalies: The Echo, The Borrower, The Root Signal.
- Residents: Mara Vellis, Tom Arlen, June Calder.
- Tools: Signal Meter, Resonance Recorder, Flash Camera, Seal Kit.
- Persistent rewards: agency reputation, research points, six unique artifacts, three radio fragments.

## Daily design

The featured case derives from the UTC date through `SeedService`. Practice seeds are deterministic from the profile and practice count. No streak is stored. Missing a date can create a short town-summary line but never removes progress.

## Failure

Players may leave voluntarily. The first wrong containment attempt escalates pressure and permits one recovery. A second wrong attempt or maximum pressure produces extraction. Evidence and journal knowledge remain.

## Signal Shift success criteria

- The player can move, pick up, process, and deliver using one action.
- Ticket icons can be followed without opening instructions.
- A complete package can be delivered in under 20 seconds.
- Overlapping tickets create routing decisions without requiring a second character.
- Practice teaches the loop without timeouts or station surges becoming punitive.
