-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:05:36 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;


entity cache_cell is
    port(
        wr_data : in std_logic;
        rd_wrn : in std_logic;
        en : in std_logic;
        rd_data : out std_logic
    );
end cache_cell;
