-- Course: CMPE 413 
-- Author: Hazael Magino
-- Design: 2to4 Decoder
-- File : decoder_2to4
-- Description: 2-to-4 decoder with enable. Job is to convert the offset into then a 4 block selection mechanism. 
-- The 2 bit index (dec_sel[1:0]).  

library ieee;
library std;
use ieee.std_logic_1164.all; 

entity decoder_2to4 is 

    port(
        dec_sel : in std_logic_vector(1 downto 0); -- 2 bit input 
        enable : in std_logic; -- enable signal from FSM
        y_out : out std_logic_vector(3 downto 0); -- 4-bit output for selected block 
    );
end entity decoder_2to4; 

architecture structural of decoder_2to4 is

    component inv
        port(
            in1: in std_logic;
            out1: in std_logic;
        )
    end component;

    component and3
        port(
            in1 : std_logic;
            in2: in std_logic;
            in3: in std_logic;
            out1: out std_logic
        );
    end component;

    for all: inc use entity work.inv(structural);
    for all: and3 use entity work.and3(structural);

    signal sel1_n: std_logic;
    signal sel0_n: std_logic;
    
    -- Select Lines for inverter
    inv1: inv port map(in1 => dec_sel(1), out1 => sel1_n);
    inv0: inv port map(in1 => dec_sel(0), out1 => sel0_n);

    -- Decoding Block select operations

    --Block 0 : y0 = ~(dec_sel1) & ~(dec_sel0) & enable
    --Block 1: y1 = ~(dec_sel1) & (dec_sel0) & enable
    --Block 2: y2 = (dec_sel1) & ~(dec_sel0) & enable
    --Block 3: y3 = (dec_sel1) & (dec_sel0) & enable

    y0: and3 port map(in1 => sel1_n, in2 => sel0_n, in3 => enable, out1 => y_out(0));
    y1: and3 port map(in1 => sel1_n, in2 => dec_sel(0), in3 => enable, out1 => y_out(1));
    y2: and3 port map(in1 => dec_sel(1), in2 => sel0_n, in3 => enable, out1 => y_out(2));
    y3: and3 port map(in1 => dec_sel(1), in2 => dec_sel(0), in3 => enable, out1 => y_out(3));

end architecture structural; 




