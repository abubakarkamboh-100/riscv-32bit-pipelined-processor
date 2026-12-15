`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/03/2026 08:54:04 AM
// Design Name: 
// Module Name: memory
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module memory(
    output [31:0] instruction_code,
    input clk,
    input rst,
    input [31:0] pc
);
    reg [7:0] mem [0:511];
    wire [6:0] addr;
    integer i;
    assign addr = pc[8:2];
    assign instruction_code = {
        mem[{addr,2'b11}],
        mem[{addr,2'b10}],
        mem[{addr,2'b01}],
        mem[{addr,2'b00}]
    };
    initial begin
        for (i = 0; i < 512; i = i + 1)
            mem[i] = 8'h00;
        mem[3]=8'h00; mem[2]=8'h94; mem[1]=8'h03; mem[0]=8'h33;
        mem[7]=8'h40; mem[6]=8'h01; mem[5]=8'h00; mem[4]=8'hb3;
        mem[11]=8'h00; mem[10]=8'ha0; mem[9]=8'h85; mem[8]=8'h13;
        mem[15]=8'h03; mem[14]=8'hf2; mem[13]=8'hc7; mem[12]=8'h13;
        mem[19]=8'h00; mem[18]=8'h13; mem[17]=8'h67; mem[16]=8'hb3;
        mem[23]=8'h00; mem[22]=8'ha7; mem[21]=8'h78; mem[20]=8'h33;
        mem[27]=8'h00; mem[26]=8'h20; mem[25]=8'h98; mem[24]=8'hb3;
        mem[31]=8'h00; mem[30]=8'h27; mem[29]=8'h59; mem[28]=8'h33;
        mem[35]=8'h00; mem[34]=8'hf2; mem[33]=8'he9; mem[32]=8'h93;
        mem[39]=8'h0f; mem[38]=8'h02; mem[37]=8'hfa; mem[36]=8'h13;
        mem[43]=8'h00; mem[42]=8'h20; mem[41]=8'h9a; mem[40]=8'h93;
        mem[47]=8'h00; mem[46]=8'h15; mem[45]=8'h5b; mem[44]=8'h13;
        mem[51]=8'h00; mem[50]=8'ha0; mem[49]=8'h20; mem[48]=8'h23;
        mem[55]=8'h00; mem[54]=8'h00; mem[53]=8'h2b; mem[52]=8'h83;
        mem[59]=8'h00; mem[58]=8'ha0; mem[57]=8'h02; mem[56]=8'h23;
        mem[63]=8'h00; mem[62]=8'h40; mem[61]=8'h0c; mem[60]=8'h03;
        mem[67]=8'h00; mem[66]=8'ha0; mem[65]=8'h14; mem[64]=8'h23;
        mem[71]=8'h00; mem[70]=8'h80; mem[69]=8'h1c; mem[68]=8'h83;
        mem[75]=8'h00; mem[74]=8'h20; mem[73]=8'h84; mem[72]=8'h63;
        mem[79]=8'h00; mem[78]=8'h00; mem[77]=8'h94; mem[76]=8'h63;
        mem[83]=8'h00; mem[82]=8'h11; mem[81]=8'h44; mem[80]=8'h63;
        mem[87]=8'h00; mem[86]=8'h20; mem[85]=8'hd4; mem[84]=8'h63;
        mem[91]=8'h06; mem[90]=8'h30; mem[89]=8'h0e; mem[88]=8'h93;
        mem[95]=8'h00; mem[94]=8'h00; mem[93]=8'h2f; mem[92]=8'h03;
        mem[99]=8'h01; mem[98]=8'hef; mem[97]=8'h0d; mem[96]=8'h33;
        mem[103]=8'h00; mem[102]=8'h00; mem[101]=8'h94; mem[100]=8'h63;
        mem[107]=8'h06; mem[106]=8'h30; mem[105]=8'h0d; mem[104]=8'h93;
        mem[111]=8'h00; mem[110]=8'h70; mem[109]=8'h0e; mem[108]=8'h13;
    end
endmodule


