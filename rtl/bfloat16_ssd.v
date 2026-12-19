`timescale 1ns / 1ps

module ssd (
    input clk,btnC, btnU, btnD, btnL, btnR, 
    input [15:0] sw,                   
    output reg [15:0] led              
);  
    reg [15:0] ssd[0:3];  // ssd[2]=A, ssd[3]=B, ssd[0]=Sum, ssd[1]=Diff
    wire divclk;
    wire [15:0] sum,diff;
    reg [15:0] result,result_reg;
    reg prev_btnC;


    initial
     begin  
        ssd[0] = 16'h0000; // sum
        ssd[1] = 16'h0000; // diff
        ssd[2] = 16'h0000; // A
        ssd[3] = 16'h0000; // B
        result = 16'h0000;
        result_reg = 16'h0000;
        prev_btnC = 1'b0;
    end

   //Instantiating adder module
   bfloat16_adder A1 (.A(ssd[2]),.B(ssd[3]),.sum(sum));

   //Instantiating subtractor module
   bfloat16_subtractor D1 (.A(ssd[2]),.B(ssd[3]),.diff(diff));
    
   //Instantiating clock divider module
   clk_divider clkD(.clk(clk), .clkOut(divclk));
  
  
    //storing A or B
    always @(posedge divclk) begin
        if (btnC) begin
            if (btnL && !btnR)
                ssd[2] <= sw; 
            else if (btnR && !btnL)
                ssd[3] <= sw;
        end
    end


    // display 
    always @(*) begin
        case ({btnU, btnD, btnL, btnR})
            4'b1000: result = ssd[0]; // Display sum
            4'b0100: result = ssd[1]; // Display diff
            4'b0010: result = ssd[2]; // Display A
            4'b0001: result = ssd[3]; // Display B
            default: result = result_reg; // Hold last result
        endcase
    end


    //  Storing sum or diff 
    always @(posedge divclk) begin
        if (btnC && !prev_btnC) begin
            if (btnU && !btnD)
                ssd[0] <= sum; // Store sum
            else if (btnD && !btnU)
                ssd[1] <= diff; // Store diff
            result_reg <= result; 
        end
        prev_btnC <= btnC; 
    end


    //  LED output 
    always @(*) begin
        led = result;
    end

endmodule