-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:03:39 2026


library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity xnor_2 is
  port (
    in1  : in  std_logic;
    in2  : in  std_logic;
    out1 : out std_logic);
end xnor_2;
