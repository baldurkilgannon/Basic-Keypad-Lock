# Basic-Keypad-Lock
The design for this project is a 12-key keypad lock that checks whether a fixed 4-digit passcode (digits 0–9) is entered in order. It is a sequential circuit: a 5-state machine tracks how many digits have been entered correctly, and it closes the switch only in the final state, sending an electrical signal to whatever device needs to be activated when the passcode is entered. The switch opens again when the # key (or the * key) is pressed, locking the device and protecting our treasures from would-be thieves, or thwarting their efforts if the vault is empty. The design was simulated in Verilog before it was built, and the testbench passed every test, including the cases that confirm its known limitations.

The lock uses 12 breakout boards for Cherry MX-style mechanical key switches, arranged in a 3×4 grid for the digits 0–9 plus * (clear) and # (lock). The passcode is set by DIP switches inside the enclosure, so it can only be changed while the device is open; the prototype uses four jumper wires in the same place, with the DIP switch module as a drop-in upgrade.

The main drawback is that the code’s only protection is physical: anyone with access to the inside of the enclosure can read or change the DIP switches. The alternatives were rotary switches. The 2P10T switches are expensive and bulky, and the cheaper 1P12T switches are still large and difficult to panel-mount, so the readable code was accepted as a reasonable risk. Other known limitations: there is no key-mashing detection, no limit on guessing attempts, and no mechanical backup entry, so a power failure while locked leaves the owner locked out. Presses shorter than about 10 ms are ignored by the debounce circuit. Electrical noise could also push the circuit into an unused “illegal” state, which would leave the lock open until * or # is pressed.

[Semester Project Report](https://github.com/baldurkilgannon/Basic-Keypad-Lock/blob/main/project-turnin/project.md)

![State Diagram](https://github.com/user-attachments/assets/9554fa75-3367-4462-b474-a6b459049f41)

![Keypad Diagram](https://github.com/user-attachments/assets/bb468cec-fe84-4816-9e44-ef60d7f1c1a8)

