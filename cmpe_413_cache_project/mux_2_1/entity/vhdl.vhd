-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:22:21 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity mux_2_1 is
  port (
    in0  : in  std_logic;
    in1  : in  std_logic;
    sel  : in  std_logic;
    out1 : out std_logic);
end mux_2_1;
