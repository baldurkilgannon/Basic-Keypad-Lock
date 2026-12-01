`timescale 1ns/1ps
// ============================================================================
// keypad_lock_v attempt 238485
// ----------------------------------------------------------------------------
// Things I haven't made:
//   * No add-ons: no mash detector, no illegal-state clear, and * and #
//     BOTH clear the lock (even while it is open).
//   * The next-state logic is written gate by gate, exactly as wired on the
//     state board, so this file also checks the K-map equations.
//   * The output is Q2 itself (green LED on when Q2 = 1).
//
// Clocking: clk is one clean rising edge per digit press. On the breadboard
// that edge comes from the debounce filter and 74LS14 pin 10 (no 555).
// Keys are active-HIGH here (1 = pressed) for readability; on the
// breadboard they are active-low.  This is probably fine.
//
// States (Q2 Q1 Q0): 000 S0, 001 S1, 010 S2, 011 S3, 100 S4 (open).
//
// https://www.amazon.com/dp/096503917X this is the book I used as reference
// it is old, you can tell by the smell
// I also used google a bunch, gemini was not as helpful as you'd think
//
// ============================================================================

module keypad_lock (
    input        clk,        // 74LS14 pin 10 (CLK): one rising edge
    input        por,        // power-on reset (1 = resetting)
    input  [9:0] keys,       // digit keys: keys[0] = key 0 ... keys[9] = key 9
    input        star,       // * key (1 = pressed)
    input        hash,       // # key (1 = pressed)
    input  [9:0] bank1,      // bank input for the 1st digit (one bit set)
    input  [9:0] bank2,      // bank input for the 2nd digit
    input  [9:0] bank3,      // bank input for the 3rd digit
    input  [9:0] bank4,      // bank input for the 4th digit
    output [2:0] state_out,  // Q2 Q1 Q0
    output       green_led,  // on while open   (LED on Q2')
    output       red_led     // on while locked (LED on Q2)
);

    // ---- State board: two 74LS74 chips (three D flip-flops) ----
    reg [2:0] q;             // q[2] = Q2, q[1] = Q1, q[0] = Q0
    // I think this is right, math is hard

    // ---- Code and match module (strip 2 on da breadboard) ----
    // 74LS138: one line per state S0-S3 with states 100-111 select nothing
    // decoder/multiplexer thingy converts 3 bits to 8 active low outputs
    wire y0 = (q == 3'd0);
    wire y1 = (q == 3'd1);
    wire y2 = (q == 3'd2);
    wire y3 = (q == 3'd3);

    // 74LS32 match terms: "this state AND its code key is pressed".
    // i'm learneding
    wire t0 = y0 & |(keys & bank1);
    wire t1 = y1 & |(keys & bank2);
    wire t2 = y2 & |(keys & bank3);
    wire t3 = y3 & |(keys & bank4);

    // 74LS08 combine (M' is the active-low version of this).
    // this is where the magic happens
    wire match = t0 | t1 | t2 | t3;

    // ---- Core (strip 1 on da breadboard): valid press ----
    wire ok = 1'b1;          // OK row: held high by its pull-up in this version
    wire v  = match & ok;    // 74LS08 pin 11 using creative names

    // ---- Next-state gates (state board) ----
    // state machines are still new but I think I worked out the validity of it by hand
    // i don't know i am not very good with computer
    // i also had to look up the operators because I learned C++ in 2000 and went to a UIL competition
    // we got second place
    // 
    // U4 (old designator to keep track of the chips) 74LS08 and 74LS86, gate for gate:
    wire d0 = v & ~q[0];     // U4 gate 1: V AND Q0_n            -> D0
    wire x  = q[1] & q[0];   // U4 gate 2: Q1 AND Q0              -> X
    wire p  = q[1] ^ q[0];   // 74LS86 gate 1: Q1 XOR Q0          -> P
    wire d1 = v & p;         // U4 gate 3: V AND P                -> D1
    wire y  = v & x;         // U4 gate 4: V AND X                -> Y
    wire d2 = q[2] ^ y;      // 74LS86 gate 2: Q2 XOR Y           -> D2

    // ---- clear: *, # or power-on reset ----
    wire clr = por | star | hash;

    // ---- flippity flops ----
    always @(posedge clk or posedge clr) begin
        if (clr)
            q <= 3'b000;
        else
            q <= {d2, d1, d0};
    end

    assign state_out = q;
    assign green_led = q[2];
    assign red_led   = ~q[2];

endmodule
