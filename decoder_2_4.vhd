--
-- Entity: decoder_2_4
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On:
--
-- 2-to-4 decoder: exactly one output is 1, chosen by sel.
-- Used to pick a block (address bits 3:2) and a byte (address bits 1:0).
--
library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity decoder_2_4 is
  port (
    sel  : in  std_logic_vector(1 downto 0);
    dout : out std_logic_vector(3 downto 0));
end decoder_2_4;

architecture structural of decoder_2_4 is

  -- TODO: component declarations and internal signals.

begin

  -- TODO: write the truth table, then one equation per output.
  --   * dout(0) = ?  ...  dout(3) = ?
  --   * How many inverters do you need?
  --   * Do you need an enable input, or can the cell's CE logic
  --     combine block and byte selects instead?

end structural;
