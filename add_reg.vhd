-- Entity: in_reg
-- Architecture: structural 
-- Author: Hazael Magino
-- Created: 10/29/2026
-- Decription: 8-bit 2to1 multiplexer built from 8 instances of 1-bit MUX (mux_2_1).
-- Sel = 0 passes 8 bt in0, sel = 1 pass 8 bit in1.


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity add_reg is
    port(

        addr_d : in std_logic_vector(5 downto 0);
        load : in std_logic;
        clk : in std_logic;
        reset : in std_logic;
        addr_q : out std_logic_vector(7 downto 0)

    );

end add_reg;

architecture structural of add_reg is

    component dff
        port(
            d: in std_logic;
            clk: in std_logic;
            reset: in std_logic;
            q: out std_logic
        );
    end component;

    for all: dff use entity work.dff(structural);

begin
    dff0: dff port map(d => addr_d(0), clk => clk, reset => reset, q => addr_q(0));
    dff1: dff port map(d => addr_d(1), clk => clk, reset => reset, q => addr_q(1));
    dff2: dff port map(d => addr_d(2), clk => clk, reset => reset, q => addr_q(2));
    dff3: dff port map(d => addr_d(3), clk => clk, reset => reset, q => addr_q(3));
    dff4: dff port map(d => addr_d(4), clk => clk, reset => reset, q => addr_q(4));
    dff5: dff port map(d => addr_d(5), clk => clk, reset => reset, q => addr_q(5));

end structural;