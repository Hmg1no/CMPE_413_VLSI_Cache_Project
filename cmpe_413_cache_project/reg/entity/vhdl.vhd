-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:04:42 2026


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity reg is
    port(

        d : in std_logic;
        load : in std_logic;
        clk : in std_logic;
        rst_n : in std_logic;
        q : out std_logic

    );

end reg;
