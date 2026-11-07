-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
<<<<<<< HEAD
-- on Tue Nov  3 11:06:27 2026
=======
-- on Fri Nov  6 14:38:40 2026
>>>>>>> 27ccd6f8a03383d7b0034187a01412655460b99f


library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity decoder_2_4 is 
    port(
        dec_sel : in std_logic_vector(1 downto 0); -- 2 bit input 
        enable : in std_logic; -- enable signal from FSM
        y_out : out std_logic_vector(3 downto 0) -- 4-bit output for selected block 
    );
end decoder_2_4; 
