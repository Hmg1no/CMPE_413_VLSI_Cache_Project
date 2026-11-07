-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:26:02 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;


entity mem_addr_latch is
    port(
        addr_d : in std_logic_vector(3 downto 0);
        mem_en : in std_logic;
        gnd : in std_logic;
        addr_q : out std_logic_vector(5 downto 0)
    );
end mem_addr_latch;
