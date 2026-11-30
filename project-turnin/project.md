Randall Newsom\
EE2320\
Semester Project

The project I chose was to construct a 12-key keypad lock made from discrete digital logic with no microcontroller. The user would enter a 4-digit passcode (0-9) on a 3x4 keypad of Cherry MX style mechanical keyboard switches soldered to breakout boards [1], and the circuit checks each digit entered in order. The passcode is set on a bank of DIP switches independent of the keypad. It is a 5-state Moore machine with three D flip-flops that count the number of correct digits with the wrong input sending it back to the start. If it reaches 4 correct digits the machine reaches an "open" state that drives the unlock signal and status light. The state can be cleared with # or * and if there is a power loss it's logic will start in the locked state.

I committed to a design on paper sketching out a logic diagram for the input circuit, the clear and reset logic, the decoder and the flip-flips. I also used K-maps and the QM method to double-check that the simplification. I then wrote a design in Verilog, and it passed every testbench test. I then made the design decision to implement the design on a breadboard. I learned I would need to implement a debounce filter [2] because this is typically handled in the microcontroller. I combined all the modules together; the key reader to turn a key press into a strobe, a debounce filter, power-on reset, and clear logic, a decoder and the gates to compare key presses against the current digit of the passcode, and the flip-flops and next-state gates.

[Verilog](https://github.com/baldurkilgannon/Basic-Keypad-Lock/blob/main/verilog/keypad_lock_model_v2.v)

[Verilog Test Bench](https://github.com/baldurkilgannon/Basic-Keypad-Lock/blob/main/verilog/keypad_lock_model_v2_TB.v)

This project taught me numerous lessons. One is that you can overthink something simple. The other is that I am not very good at soldering (but I got there). I was convinced I needed an oscillating signal for the key presses to register but the D flip-flops only care about the rising edge of CLK. I also started to make a multi-keypress detector (a mash detector if you will) but it would've been 5 more chips to the project. As I finished the build I started to realize that with each level of complexity it meant more connections, which meant more to debug and test. So, I simplified as much of the design as I could to control the scope of the project and prevent feature sprawl. This led to a functional, modular, and extensible design that can be expanded if desired.

1\. https://www.sparkfun.com/cherry-mx-switch-breakout.html

2\. https://forum.digikey.com/t/switch-bounce-in-mechanical-switch-and-debounce-circuit/14231

![Project photo](https://github.com/user-attachments/assets/d66a3fcf-6642-4314-8383-32cbba50e9f2)
