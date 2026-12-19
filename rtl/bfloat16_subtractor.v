module bfloat16_subtractor(
    input [15:0] A, B,
    output reg [15:0] diff
); 
    reg [16:0] m1, m2, m;
    reg [6:0] m_rounded;
    reg [7:0] e;
    reg sign;
    reg [7:0] shift_amount;
    reg [3:0] norm_shift;
    reg guard,round,sticky,lsb;  

    always @(*)
     begin
     
        // mantissa alignment and exponent assignment
        if (A[14:7] > B[14:7])
         begin
            shift_amount = A[14:7] - B[14:7];
            m2 = {1'b1, B[6:0], 8'b0} >> shift_amount;
            m1 = {1'b1, A[6:0], 8'b0};
            e  = A[14:7];
        end 
        else if (B[14:7] > A[14:7])
         begin
            shift_amount = B[14:7]- A[14:7];
            m1 = {1'b1, A[6:0], 8'b0} >> shift_amount;
            m2 = {1'b1, B[6:0], 8'b0};
            e  =B[14:7];
        end
         else 
         begin
            m1 = {1'b1, A[6:0], 8'b0};
            m2 = {1'b1, B[6:0], 8'b0};
            e  = A[14:7];
        end


        // arthematics of mantissa
        if (A[15] == B[15])  //both have same sign
        begin
            if (m1 >= m2)
             begin
                m = m1 - m2;
                sign = A[15];
            end
             else 
             begin
                m = m2 - m1;
                sign = B[15];
            end
        end
         else   //both have opposite sign
          begin
            m = m1 + m2;
            sign = A[15];
        end

        if (m[16]) begin
            m = m >> 1;
            e = e + 1;
        end 


            //normalisation
                norm_shift = 0;
    if (m != 0) begin
        casez (m)
            17'b01???????????????: norm_shift = 0;
            17'b001??????????????: norm_shift = 1;
            17'b0001?????????????: norm_shift = 2;
            17'b00001????????????: norm_shift = 3;
            17'b000001???????????: norm_shift = 4;
            17'b0000001??????????: norm_shift = 5;
            17'b00000001?????????: norm_shift = 6;
            17'b000000001????????: norm_shift = 7;
            17'b0000000001???????: norm_shift = 8;
            17'b00000000001??????: norm_shift = 9;
            17'b000000000001?????: norm_shift = 10;
            17'b0000000000001????: norm_shift = 11;
            17'b00000000000001???: norm_shift = 12;
            17'b000000000000001??: norm_shift = 13;
            17'b0000000000000001?: norm_shift = 14;
            17'b00000000000000001: norm_shift = 15;
            default: norm_shift = 0;
        endcase
        
        m = m << norm_shift;
        e = e - norm_shift;
    end


    //rounding
         guard  = m[7];
         round  = m[6];
         sticky = |m[5:0];
         lsb    = m[8];
        if (guard && (round || sticky || lsb)) 
        begin
            m[16:8] =m[16:8] + 1;
             if (m[16])
              begin
            m = m >> 1;
            e = e + 1;
            end
        end
     
     
     //post normalisation
                norm_shift = 0;
    if (m != 0)
     begin
        casez (m)
            17'b01???????????????: norm_shift = 0;
            17'b001??????????????: norm_shift = 1;
            17'b0001?????????????: norm_shift = 2;
            17'b00001????????????: norm_shift = 3;
            17'b000001???????????: norm_shift = 4;
            17'b0000001??????????: norm_shift = 5;
            17'b00000001?????????: norm_shift = 6;
            17'b000000001????????: norm_shift = 7;
            17'b0000000001???????: norm_shift = 8;
            17'b00000000001??????: norm_shift = 9;
            17'b000000000001?????: norm_shift = 10;
            17'b0000000000001????: norm_shift = 11;
            17'b00000000000001???: norm_shift = 12;
            17'b000000000000001??: norm_shift = 13;
            17'b0000000000000001?: norm_shift = 14;
            17'b00000000000000001: norm_shift = 15;
            default: norm_shift = 0;
        endcase
        
        m = m << norm_shift;
        e = e - norm_shift;
    end
    
    
    //assignment of final mantissa 
            m_rounded=m[14:8];


      //extremes adjustment
if (e >= 8'hFF) 
        begin
            e = 8'hFF;
        end

      // final output
        diff = {sign, e, m_rounded};

    end
endmodule