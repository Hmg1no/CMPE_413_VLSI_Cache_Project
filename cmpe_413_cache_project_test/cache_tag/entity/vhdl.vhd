-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:35:01 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity cache_tag is
    port(
        tag_in : in std_logic_vector(1 downto 0);
        en : in std_logic;
        rd_wrn : in std_logic;
        tag_out : out std_logic_vector(1 downto 0)
    );
end cache_tag;
