--
-- Entity: inv
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--
library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity inv is
  port (
    in1  : in  std_logic;
    out1 : out std_logic);
end inv;

architecture structural of inv is

begin

  out1 <= not in1;

end structural;
