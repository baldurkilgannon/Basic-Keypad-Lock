# Boolean Algebra and Equations

**Notation:** · = AND, + = OR, ⊕ = XOR, ' = NOT. Signals ending in ' are **active-low**: 0 means active.

State bits are **Q2 Q1 Q0**: S0 = 000, S1 = 001, S2 = 010, S3 = 011, S4 = 100 (open). **V** = 1 when the key just pressed is the correct digit for the current state.

---

## 1. Next-State Equations (from K-maps and QM)

| Flip-flop input | Minterms | Minimized |
|---|---|---|
| D0 | Σm(1, 5) + d(9–15) | **D0 = Q0' · V** |
| D1 | Σm(3, 5) + d(9–15) | **D1 = Q1'·Q0·V + Q1·Q0'·V** |
| D2 | Σm(7, 8) + d(9–15) | **D2 = Q2 + Q1·Q0·V** |

### D1: factoring to an XOR

| Step | Expression | Reason |
|---|---|---|
| 1 | D1 = Q1'·Q0·V + Q1·Q0'·V | From the K-map / QM |
| 2 | D1 = V · (Q1'·Q0 + Q1·Q0') | Factor out V (distributive law) |
| 3 | **D1 = V · (Q1 ⊕ Q0)** | Definition of XOR |

Built as **P = Q1 ⊕ Q0** (74LS86) and **D1 = V · P** (74LS08): two gates instead of two 3-input ANDs and an OR.

### D2: replacing the OR with an XOR

| Step | Expression | Reason |
|---|---|---|
| 1 | D2 = Q2 + Q1·Q0·V | From the K-map / QM |
| 2 | A + B = A·B' + A'·B + A·B | Expand OR into minterms |
| 3 | A ⊕ B = A·B' + A'·B | Definition of XOR |
| 4 | A + B = A ⊕ B **when A·B = 0** | Steps 2 and 3 differ only by A·B |
| 5 | Q2 · (Q1·Q0·V) = 0 | Q2 = 1 only in S4 (100), where Q1 = Q0 = 0 |
| 6 | **D2 = Q2 ⊕ (Q1·Q0·V)** | Steps 4 and 5 |

Built as **X = Q1 · Q0**, **Y = V · X** (74LS08) and **D2 = Q2 ⊕ Y** (74LS86). This reuses the XOR chip already on the board instead of adding a 74LS32.

### Next-state logic as built

| Signal | Equation | Chip and pins |
|---|---|---|
| D0 | V · Q0' | State 74LS08, pins 1, 2 → 3 |
| P | Q1 ⊕ Q0 | 74LS86, pins 1, 2 → 3 |
| D1 | V · P | State 74LS08, pins 9, 10 → 8 |
| X | Q1 · Q0 | State 74LS08, pins 4, 5 → 6 |
| Y | V · X | State 74LS08, pins 12, 13 → 11 |
| D2 | Q2 ⊕ Y | 74LS86, pins 4, 5 → 6 |

Total: **4 AND + 2 XOR** gates.

---

## 2. Strobe (any digit pressed): De Morgan

Each key line is pulled up to +5 V and shorted to GND when pressed, so **Kn = 0** means "key n pressed."

| Step | Expression | Reason |
|---|---|---|
| 1 | STROBE' = K1 · K2 · K3 · … · K9 · K0 | AND of all key lines |
| 2 | STROBE' = (K1' + K2' + … + K0')' | De Morgan |
| 3 | **STROBE' = 0 when any digit is pressed** | K1' + … + K0' means "any key pressed" |

An AND of active-low signals is an active-low OR. It's built as a tree of 2-input ANDs (9 gates, 10 inputs → 1 output):

| Level | Gates |
|---|---|
| 1 | a = K1·K2, b = K3·K4, c = K5·K6, d = K7·K8, g = K9·K0 |
| 2 | e = a·b, f = c·d |
| 3 | h = e·f |
| 4 | **STROBE' = h·g** |

**Clock:** CLK = DB', where DB is STROBE' after the 470 Ω / 10 µF debounce, inverted by the 74LS14 Schmitt trigger. Each press gives one clean rising edge.

---

## 3. Clear (#, \*, or power-on)

| Signal | Equation | Equivalent |
|---|---|---|
| HS' | HASH' · STAR' | (HASH + STAR)' |
| CLR' | HS' · POR' | **(HASH + STAR + POR)'** |

**CLR' = 0 if #, \*, or power-on reset is active.** It goes straight to the active-low CLR pins of all three flip-flops, so no inverter is needed.

---

## 4. Code Check

### Decoder (74LS138): one active-low output per minterm

| Output | Equation | Low in |
|---|---|---|
| Y0' | (Q2'·Q1'·Q0')' | S0 |
| Y1' | (Q2'·Q1'·Q0)' | S1 |
| Y2' | (Q2'·Q1·Q0')' | S2 |
| Y3' | (Q2'·Q1·Q0)' | S3 |

In S4 (100), none of Y0'–Y3' is low.

### DIP banks

With switch k ON in bank i, key line Kk is connected to BANKi, so **BANKi = Kk** (pulled up to 1 when that key isn't pressed).

Code 1-9-8-4: BANK1 = K1, BANK2 = K9, BANK3 = K8, BANK4 = K4.

### Match (74LS32 + 74LS08)

| Step | Expression | Reason |
|---|---|---|
| 1 | Ti = Yi' + BANKi | 74LS32 OR gate |
| 2 | Ti = (Yi · BANKi')' | De Morgan |
| 3 | **Ti = 0 only on a correct press for position i** | Yi · BANKi' = "position i **and** its key is pressed" |
| 4 | M' = T0 · T1 · T2 · T3 | Code 74LS08 |
| 5 | M' = (Y0·BANK1' + Y1·BANK2' + Y2·BANK3' + Y3·BANK4')' | De Morgan |
| 6 | **M' = 0 when the pressed key is correct for the current state** | Any Ti = 0 pulls M' low |

| Signal | Equation | Chip and pins |
|---|---|---|
| MATCH | (M')' | 74LS14, pin 9 → 8 |
| V | MATCH · OK | Bottom 74LS08, pins 12, 13 → 11 |

OK is held at 1 by a pull-up (reserved for a mash detector), so in this build **V = MATCH**.

---

## 5. Outputs (Moore machine: outputs depend only on state)

| Output | Equation | LED wiring |
|---|---|---|
| OPEN | Q2 | Blue: +5 V → 1 kΩ → LED → Q2' |
| LOCKED | Q2' | Red: +5 V → 1 kΩ → LED → Q2 |

| State | Q2 Q1 Q0 | OPEN | LOCKED |
|---|---|---|---|
| S0–S3 | 000–011 | 0 | 1 |
| S4 | 100 | 1 | 0 |

---

## 6. Unused States

States 101, 110 and 111 are never reached in normal use: power-on reset and #/\* always clear to 000. If one were reached, the decoder selects no bank, so V = 0, and the equations give:

| D2 | D1 | D0 | Next state |
|---|---|---|---|
| Q2 ⊕ 0 = 1 | 0 | 0 | 100 (S4) |

So an unused state goes to S4 on the next key press. This is why the power-on reset matters.
