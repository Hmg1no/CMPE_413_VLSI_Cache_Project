--
-- Entity: cpu_data_latch
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;


entity cpu_data_latch is
    port(
        data_d : in std_logic_vector(7 downto 0);
        cpu_en : in std_logic;
        data_q : out std_logic_vector(7 downto 0)
    );
end cpu_data_latch;

architecture structural of cpu_data_latch is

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

    latch0: Dlatch port map(d => data_d(0), clk => cpu_en, q => data_q(0), qbar => open);
    latch1: Dlatch port map(d => data_d(1), clk => cpu_en, q => data_q(1), qbar => open);
    latch2: Dlatch port map(d => data_d(2), clk => cpu_en, q => data_q(2), qbar => open);
    latch3: Dlatch port map(d => data_d(3), clk => cpu_en, q => data_q(3), qbar => open);
    latch4: Dlatch port map(d => data_d(4), clk => cpu_en, q => data_q(4), qbar => open);
    latch5: Dlatch port map(d => data_d(5), clk => cpu_en, q => data_q(5), qbar => open);
    latch6: Dlatch port map(d => data_d(6), clk => cpu_en, q => data_q(6), qbar => open);
    latch7: Dlatch port map(d => data_d(7), clk => cpu_en, q => data_q(7), qbar => open);

end structural;