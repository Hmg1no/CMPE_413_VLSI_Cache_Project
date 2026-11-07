-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:22:21 2026


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity mux2_8 is
    port(

        in0 : in std_logic_vector(7 downto 0);
        in1 : in std_logic_vector(7 downto 0);
		sel : in std_logic;
		out1 : out std_logic_vector(7 downto 0)

    );

end mux2_8;
