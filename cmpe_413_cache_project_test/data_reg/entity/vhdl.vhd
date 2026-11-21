-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:06:41 2026


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity data_reg is
    port(

        data_d : in std_logic_vector(7 downto 0);
        load : in std_logic;
        clk : in std_logic;
        reset : in std_logic;
        data_q : out std_logic_vector(7 downto 0)

    );

end data_reg;
