`timescale 1ns/1ps
// ============================================================================
// testbench
// ----------------------------------------------------------------------------
// Presses keys on the model and checks the state after each step.
// Using 1-9-8-4 - ominous portents
// The last section checks two KNOWN LIMITATIONS of THE DEVICE: it passes when
// the model shows the weakness exactly as documented in the design doc.
// ============================================================================
 
module tb_keypad_lock_v1;
 
    reg        clk, por, star, hash;
    reg  [9:0] keys;
    reg  [9:0] bank1, bank2, bank3, bank4;
    wire [2:0] state_out;
    wire       green_led, red_led;
 
    integer pass, fail;
 
    keypad_lock dut (
        .clk(clk), .por(por), .keys(keys), .star(star), .hash(hash),
        .bank1(bank1), .bank2(bank2), .bank3(bank3), .bank4(bank4),
        .state_out(state_out), .green_led(green_led), .red_led(red_led)
    );
 
    // ---------------------------------------------------------------
    // Helper task is helping
    // ---------------------------------------------------------------
 
    // Press and release one digit. The clock edge happens while the key
    // is held, like the debounced CLK on the breadboard.
    task press_digit;
        input integer d;
        begin
            keys = 10'b0;
            keys[d] = 1'b1;
            #10 clk = 1'b1;
            #10 clk = 1'b0;
            #10 keys = 10'b0;
            #10;
        end
    endtask
 
    // Press several digits at once (for the mash limitation that doesn't work).
    task press_keys;
        input [9:0] pattern;
        begin
            keys = pattern;
            #10 clk = 1'b1;
            #10 clk = 1'b0;
            #10 keys = 10'b0;
            #10;
        end
    endtask
 
    task press_star;
        begin
            star = 1'b1; #10 star = 1'b0; #10;
        end
    endtask
 
    task press_hash;
        begin
            hash = 1'b1; #10 hash = 1'b0; #10;
        end
    endtask
 
    task enter_code;
        begin
           press_digit(1); press_digit(9); press_digit(8); press_digit(4);
        end
    endtask
 
    // Set the four DIP banks: one switch ON per bank (bit k = switch k ON).
    task set_code;
        input integer a, b, c, d;
        begin
            bank1 = 10'd1 << a;
            bank2 = 10'd1 << b;
            bank3 = 10'd1 << c;
            bank4 = 10'd1 << d;
        end
    endtask
 
    // Check the state and both LEDs. Green is on exactly when Q2 = 1.
    task check;
        input [2:0]    exp;
        input [8*64:1] name;
        begin
            #1;
            if (state_out === exp && green_led === exp[2] && red_led === ~exp[2]) begin
                pass = pass + 1;
                $display("PASS  %0s", name);
            end else begin
                fail = fail + 1;
                $display("FAIL  %0s  (state=%b green=%b red=%b, expected state=%b)",
                         name, state_out, green_led, red_led, exp);
            end
        end
    endtask
 
    // ---------------------------------------------------------------
    // Tests I didn't study for
    // ---------------------------------------------------------------
    initial begin
        $dumpfile("keypad_lock_v1.vcd");
        $dumpvars(0, tb_keypad_lock_v1);
 
        pass = 0; fail = 0;
        clk = 0; keys = 0; star = 0; hash = 0;
        set_code(2, 4, 1, 3);
 
        // Power-up
        por = 1; #20 por = 0; #20;
        check(3'd0, "Power-up: locked in S0, red on");
 
        // Correct code, one step at a time
        press_digit(1); check(3'd1, "1st correct digit -> S1");
        press_digit(9); check(3'd2, "2nd correct digit -> S2");
        press_digit(8); check(3'd3, "3rd correct digit -> S3");
        press_digit(4); check(3'd4, "4th correct digit -> S4, green on");
 
        // While open, check the funny numbers (not the REAL funny numbers)
        press_digit(6); check(3'd4, "Digit while open is ignored");
        press_digit(7); check(3'd4, "First code digit while open is ignored");
        press_hash;     check(3'd0, "# relocks");
        enter_code;     check(3'd4, "Unlocks again");
        press_star;     check(3'd0, "* relocks too (Version 1 behavior)");
 
        // Wrong digit at each position
        press_digit(9);                                 check(3'd0, "Wrong 1st digit stays in S0");
        press_digit(1); press_digit(5);                 check(3'd0, "Wrong 2nd digit resets");
        press_digit(1); press_digit(9); press_digit(9); check(3'd0, "Wrong 3rd digit resets");
        press_digit(1); press_digit(9); press_digit(8); press_digit(9);
                                                        check(3'd0, "Wrong 4th digit resets");
 
        // Recovery
        enter_code; check(3'd4, "Correct code after a wrong one unlocks");
        press_hash; check(3'd0, "# relocks");
 
        // * mid-entry and repeated digits
        press_digit(1); press_digit(9); press_star;
        check(3'd0, "* mid-entry clears to S0");
        press_digit(1); press_digit(1);
        check(3'd0, "2,2 resets (2nd press is wrong for S1)");
 
        // Power loss while open
        enter_code; check(3'd4, "Open before power cycle");
        por = 1; #20 por = 0; #20;
        check(3'd0, "Power-on reset while open relocks");
 
        // A DIP bank with every switch OFF
        bank4 = 10'b0;
        enter_code;
        check(3'd0, "DIP bank 4 all OFF: never opens");
        set_code(1, 9, 8, 4);
 
        // New code with a repeated digit and key 0
        set_code(7, 0, 0, 5);
        press_digit(7); press_digit(0); press_digit(0); press_digit(5);
        check(3'd4, "New code 7-0-0-5 unlocks");
        press_hash;
        check(3'd0, "# relocks after code change");
        set_code(1, 9, 8, 4);
 
        // ---- Known limitations of THE DEVICE  ----
        $display("---- Known limitations: these pass when the weakness shows ----");
        press_keys(10'h3FF); press_keys(10'h3FF);
        press_keys(10'h3FF); press_keys(10'h3FF);
        check(3'd4, "LIMITATION: mashing all keys 4 times opens it");
        press_hash;
 
        dut.q = 3'b101; #1;
        check(3'd5, "LIMITATION: illegal state 101 shows green");
        press_digit(5);
        check(3'd4, "LIMITATION: next press lands in S4 (open)");
        press_hash;
        check(3'd0, "# still recovers from it");
 
        $display("--------------------------------------------");
        $display("%0d passed, %0d failed", pass, fail);
        $finish;
    end
 
endmodule
