--
-- Entity: and_3
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity and_3 is
  port (
    in1  : in  std_logic;
    in2  : in  std_logic;
    in3  : in  std_logic;
    out1 : out std_logic);
end and_3;

architecture structural of and_3 is

begin

  out1 <= in1 and in2 and in3;

end structural;
