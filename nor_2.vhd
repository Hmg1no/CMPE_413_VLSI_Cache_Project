--
-- Entity: nor_2
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity nor_2 is
  port (
    in1  : in  std_logic;
    in2  : in  std_logic;
    out1 : out std_logic);
end nor_2;

architecture structural of nor_2 is

begin

  out1 <= in1 nor in2;

end structural;
