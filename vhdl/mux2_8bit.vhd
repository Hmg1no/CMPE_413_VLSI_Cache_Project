-- Entity: mux2_8
-- Architecture: structural 
-- Author: Hazael Magino
-- Created: 10/29/2026
-- Decription: 8-bit 2to1 multiplexer built from 8 instances of 1-bit MUX (mux_2_1).
-- Sel = 0 passes 8 bt in0, sel = 1 pass 8 bit in1.


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity mux2_8 is
    port(

        in0 : in std_logic_vector(7 downto 0);
        in1 : in std_logic_vector(7 downto 0);
		sel : in std_logic;
		out1 : out std_logic_vector(7 downto 0)

    );

end mux2_8;

architecture structural of mux2_8 is

	component mux_2_1
		port(
			in0: in std_logic;
			in1: in std_logic;
			sel: in std_logic;
			out1: out std_logic
		);
	end component;

	for all: mux_2_1 use entity work.mux_2_1(structural); 

begin
	mux0: mux_2_1 port map(in0 => in0(0), in1 => in1(0), sel=> sel, out1 => out1(0)) ;
	mux1: mux_2_1 port map(in0 => in0(1), in1 => in1(1), sel=> sel, out1 => out1(1)) ;
	mux2: mux_2_1 port map(in0 => in0(2), in1 => in1(2), sel=> sel, out1 => out1(2)) ;
	mux3: mux_2_1 port map(in0 => in0(3), in1 => in1(3), sel=> sel, out1 => out1(3)) ;
	mux4: mux_2_1 port map(in0 => in0(4), in1 => in1(4), sel=> sel, out1 => out1(4)) ;
	mux5: mux_2_1 port map(in0 => in0(5), in1 => in1(5), sel=> sel, out1 => out1(5)) ;
	mux6: mux_2_1 port map(in0 => in0(6), in1 => in1(6), sel=> sel, out1 => out1(6)) ;
	mux7: mux_2_1 port map(in0 => in0(7), in1 => in1(7), sel=> sel, out1 => out1(7)) ;

end structural;


