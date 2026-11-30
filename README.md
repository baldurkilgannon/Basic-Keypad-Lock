# Basic-Keypad-Lock
The design for this project is a 12-key keypad lock that checks whether a fixed 4-digit passcode (digits 0–9) is entered in order. It is a sequential circuit: a 5-state machine tracks how many digits have been entered correctly, and it closes the switch only in the final state, sending an electrical signal to whatever device needs to be activated when the passcode is entered. The switch opens again when the # key (or the * key) is pressed, locking the device and protecting our treasures from would-be thieves, or thwarting their efforts if the vault is empty. The design was simulated in Verilog before it was built, and the testbench passed every test, including the cases that confirm its known limitations.

The lock uses 12 breakout boards for Cherry MX-style mechanical key switches, arranged in a 3×4 grid for the digits 0–9 plus * (clear) and # (lock). The passcode is set by DIP switches inside the enclosure, so it can only be changed while the device is open; the prototype uses four jumper wires in the same place, with the DIP switch module as a drop-in upgrade.

The main drawback is that the code’s only protection is physical: anyone with access to the inside of the enclosure can read or change the DIP switches. The alternatives were rotary switches. The 2P10T switches are expensive and bulky, and the cheaper 1P12T switches are still large and difficult to panel-mount, so the readable code was accepted as a reasonable risk. Other known limitations: there is no key-mashing detection, no limit on guessing attempts, and no mechanical backup entry, so a power failure while locked leaves the owner locked out. Presses shorter than about 10 ms are ignored by the debounce circuit. Electrical noise could also push the circuit into an unused “illegal” state, which would leave the lock open until * or # is pressed.

[Watch Video](https://github.com/baldurkilgannon/Basic-Keypad-Lock/releases/download/release/Flow_VID_20261121_231833_02_000.mp4)

[Semester Project Report](https://github.com/baldurkilgannon/Basic-Keypad-Lock/blob/main/project-turnin/project.md)

![State Diagram](https://github.com/user-attachments/assets/9554fa75-3367-4462-b474-a6b459049f41)
State Diagram created at [draw.io](https://app.diagrams.net/)

![Keypad Diagram](https://github.com/user-attachments/assets/bb468cec-fe84-4816-9e44-ef60d7f1c1a8)
SVG created with the help of [Digital](https://github.com/hneemann/Digital)

## Passive Components

### Decoupling
- Every chip has a **0.1 µF ceramic capacitor** from VCC to GND, placed close to the chip.

### Pull-up Resistors (10 kΩ to +5 V)
| Signal | Purpose |
|---|---|
| `K1`–`K9`, `K0` | Digit key lines (active-low: pressed = 0) |
| `STAR'`, `HASH'` | Reset keys (active-low) |
| `OK` | Reserved enable input, held high (mash detector not built) |
| `M'` | Match line, at 74LS14 pin 9 (open wire reads "no match") |
| `DIP BANK 1`–`4` | Code bank lines (high unless the selected key is pressed) |

### Debounce
- `STROBE'` → **470 Ω** → `DB`
- **1N4148** across the 470 Ω (anode on `STROBE'`, cathode on `DB`) to recharge the capacitor quickly on release
- **10 µF** from `DB` to GND
- `DB` → 74LS14 pin 11 (Schmitt trigger) → pin 10 = `CLK`, one clean rising edge per key press

### Power-on Reset
- +5 V → **10 kΩ** → POR node
- **10 µF** from the POR node to GND
- **1N4148** with anode on the POR node and cathode on +5 V, to discharge the capacitor when power is removed
- POR node → 74LS14 pin 1 → 2 → 3 → 4 = `POR'` (low briefly at power-on, clears the flip-flops)

### Indicator LEDs
LEDs sink current into the driving pin (LS outputs sink better than they source), so each lights when its pin is **low**.

| LED | Wiring | Lit when |
|---|---|---|
| KEYPRESS (red) | +5 V → 470 Ω → LED → 74LS14 pin 12 | A digit key is held |
| MATCH (green) | +5 V → resistor → LED → `M'` | Blinks on each correct digit |
| Q0 (green) | +5 V → 1 kΩ → LED → `Q0'` (top 74LS74 pin 6) | State bit 0 = 1 |
| Q1 (yellow) | +5 V → 1 kΩ → LED → `Q1'` (top 74LS74 pin 8) | State bit 1 = 1 |
| OPEN (blue) | +5 V → 1 kΩ → LED → `Q2'` (second 74LS74 pin 6) | Unlocked (S4) |
| LOCKED (red) | +5 V → 1 kΩ → LED → `Q2` (second 74LS74 pin 5) | Locked (S0–S3) |
