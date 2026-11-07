-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:32:43 2026


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity add_reg is
    port(

        addr_d : in std_logic_vector(5 downto 0);
        load : in std_logic;
        clk : in std_logic;
        reset : in std_logic;
        addr_q : out std_logic_vector(5 downto 0)

    );

end add_reg;
