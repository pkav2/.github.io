/////////////////////////////////////////////////////////////////////////
//The following code defines a calculator module that performs addition//
//and multiplication operations/////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////

module calculator(
	input clk,							//Clock signal
	input rst,							//Internal reset signal
	input [4:0] keycode,				//5-bit input indicating which key is pressed 
	input newkey,						//1-bit input indicating that a new key has been pressed, shouls be high for exactly one clock cycle for each press
	output reg [19:0] value );			//20-bit output register value representing the calculators display value 
			
//////////////////////Parameters//////////////////////
			
	localparam CLEARENTRY = 5'b00011;			//keycode for the button that clears the value from the x register 		
	localparam CLEARALL = 5'b00010;				//keycode for the button that clears all registers 
	localparam EQUAL = 5'b01001;				//keycode that represents the equals button
	localparam PLUS = 5'b01010;					//keycode that corresponds with the plus button being pressed
	localparam MULTIPLY = 5'b01011;				//keycode for the multiplication button
		
//////////////////////Wire Signals//////////////////////
			
	wire op;					//select input for x multiplexer, to indicate whether an operator has been pressed
	wire digit;					//select input for x multiplexer, to indicate whether a number has been pressed
	wire equalsW;				//another select input to the x multiplexer to say that equals button has been pressed
	wire clr;					//select input to the x multiplexer to indicate whether to clear the x register 
	wire CA;					//select input for the y and operator registers that will clear them
	wire CE;					//select input for the x register that will clear it 
				
//////////////////////Reg Signals//////////////////////				
				
	reg [19:0] answer;			//20-bit reg value to store the result of arithmetic operaations
	reg [19:0] yOut;			//20-bit reg value for the output of the y multiplexer 
	reg [19:0] xOut;			//20-bit reg value for the output of the x multiplexer
	reg [4:0] opOut;			//5-bit reg value for the output of the operator multiplexer
	reg [19:0] yValue;			//20-bit reg value to store the value of the calculators y register
	reg [4:0] opType;			//5-bit reg value to store the type of operator pressed 
			
/////////////////////////////////////////////////////////Combinational Logic/////////////////////////////////////////////////////////
																					
		assign clr = (CA || CE);													//clr will be 1 when either CE or CA is 1
		assign digit = (keycode[4] && newkey);										//digit will be assigned 1 the most significant bit of keycode is 1 and newkey is 1						
		assign op = ((keycode == PLUS || keycode == MULTIPLY) && newkey);			//op will be high when keycode is either equal to the code for plus or multiply, and the newkey signal is high						
		assign equalsW = (keycode == EQUAL) && newkey;								//equalsW will become high when the equals button has been pressed, which will be when newkey is 1 and keycode mathes the equals button code							
		assign CA = (keycode == CLEARALL);											//CA is high when keycode is equal to the keycode for the clearAll button					
		assign CE = (keycode == CLEARENTRY);										//CE is high when keycode is equal to the keycode for the clearEntry button
			
//////////x-multiplexer//////////
		
		always @(*)
			begin
				case({clr, digit, equalsW, op})											//the select signal for the x multiplexer are a concatenation of 4 1-bit signals	
					
					4'b0000: xOut = value;												//when all the select signals are 0, the output of the multiplexer will stay the same
					4'b0010: xOut = answer;												//when equalsW goes high and the other signals stay low, the ouput of the multiplexer will be the result of the arithmetic operation 
					4'b0100: xOut = (value << 4) & 20'hFFFF0 | keycode[3:0]; 			//when the digit signal is high and the rest of the select signals are low, xOut is shifted 4 bits to the left and the new value is put at the end of the xOut signal
					default: xOut = 20'd0;												//in all other cases, xOut will be 0 or cleared
				endcase
			end
						
//////////y-multiplexer//////////
					
		always @(*)
			begin
				case({op, CA})						//select signals for the y-multiplexer is the concatenation of op and CA
					
					2'b00: yOut = yValue;			//when both signala are 0, the output will be the current value of yValue which means that yOut will retain its value
					2'b10: yOut = value;			//when op is high and CA is 0, the value signal is copied into the yOut signal
					default : yOut = 20'd0;			//any other case, the yOut signal will be 0
				endcase
			end
		
//////////Op-multiplexer//////////		
			
		always @(*)
			begin
				case({op, CA})						//select signals for the operator-multiplexer
					
					2'b00: opOut = opType;			//when both op and CA are low, the ouput of the multiplexer will be the value of opType, its current value will be retained
					2'b10: opOut = keycode;			//when op is 1, the output of the multiplexer will be the keycode value
					default : opOut = 20'd0;		//the default value of this multiplexer is 0
				endcase
			end
						
//////////Answer-multiplexer//////////						
					
		always @(*)
			begin
				case(opType)									//answer multiplexer based on the value of opType
					
					5'b01010: answer = value + yValue;			//when opType is 01010 which is the keycode for the plus button, answer (output of this multiplexer) will be assigned the valueof value + yValue
					5'b01011: answer = value * yValue;			//when opType is 01011 which is the keycode for multiply, the output of this multiplexer will be the product of value and yValue
					default : answer = 20'd0;					//when opType is any other value, the output will be 0
				endcase
			end		
					
					
/////////////////////////////////////////////////////////Sequential Logic/////////////////////////////////////////////////////////
					
//////////x-register//////////	
		
		always @(posedge clk)					//the following happens on the positive edge of the clock
			begin			
				if(rst)							//if rst is high
					value <= 20'd0;				//value will be reset to 0
				else							//otherwise
					value <= xOut;				//value will take the value of xOut
			end
			
//////////y-register//////////	
			
		always @(posedge clk)					//the following happens on the positive edge of the clock
			begin	
				if(rst)							//if rst is 1
					yValue <= 20'd0;			//yValue will become 0
				else							//if rst is not 1
					yValue <= yOut;				//yValue will become the value of yOut
			end 	
			
//////////op-register//////////		
			
		always @(posedge clk)					//the following happens on the positive edge of the clock
			begin	
				if(rst)							//if rst goes high
					opType <= 5'd0;				//opType will then be 0
				else							//if not
					opType <= opOut;			//opType will take the value of opOut
			end
				
endmodule
			



