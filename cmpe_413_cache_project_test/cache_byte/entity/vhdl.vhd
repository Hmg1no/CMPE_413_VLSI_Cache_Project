-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:33:18 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity cache_byte is
    port(
        data_in : in std_logic_vector(7 downto 0);
        en : in std_logic;
        rd_wrn : in std_logic;
        data_out : out std_logic_vector(7 downto 0)
    );
end cache_byte;
