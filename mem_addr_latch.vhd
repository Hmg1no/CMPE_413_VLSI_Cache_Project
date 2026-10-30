--
-- Entity: mem_addr_latch
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;


entity mem_addr_latch is
    port(
        addr_d : in std_logic_vector(5 downto 0);
        mem_en : in std_logic;
        addr_q : out std_logic_vector(5 downto 0)
    );
end mem_addr_latch;

architecture structural of mem_addr_latch is

    component Dlatch
        port(
            d : in std_logic;
            clk : in std_logic;
            q : out std_logic;
            qbar : out std_logic
        );
    end component;

    for all: Dlatch use entity work.Dlatch(structural);

begin

    latch0: Dlatch port map(d => addr_d(0), clk => mem_en, q => addr_q(0), qbar => open);
    latch1: Dlatch port map(d => addr_d(1), clk => mem_en, q => addr_q(1), qbar => open);
    latch2: Dlatch port map(d => addr_d(2), clk => mem_en, q => addr_q(2), qbar => open);
    latch3: Dlatch port map(d => addr_d(3), clk => mem_en, q => addr_q(3), qbar => open);
    latch4: Dlatch port map(d => addr_d(4), clk => mem_en, q => addr_q(4), qbar => open);
    latch5: Dlatch port map(d => addr_d(5), clk => mem_en, q => addr_q(5), qbar => open);

end structural;