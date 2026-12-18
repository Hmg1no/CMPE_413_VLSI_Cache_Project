-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:33:56 2026


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity counter_4 is
    port(
        clk : in std_logic;
        reset : in std_logic;
        cnt_en : in std_logic;
        cnt : out std_logic_vector(3 downto 0);
        wait_6 : out std_logic
    );
end counter_4;
