-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:22:21 2026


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
