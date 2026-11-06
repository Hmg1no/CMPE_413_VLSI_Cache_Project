-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:26:33 2026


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
