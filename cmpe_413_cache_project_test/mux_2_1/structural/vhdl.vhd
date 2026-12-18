-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Fri Nov  6 15:22:21 2026


architecture structural of mux_2_1 is

component inv
  port (
    in1  : in  std_logic;
    out1 : out std_logic);
end component;

component tx
  port (
    sel    : in  std_logic;
    selnot : in  std_logic;
    input  : in  std_logic;
    output : out std_logic);
end component;

for all : inv use entity work.inv(structural);
for all : tx  use entity work.tx(structural);

signal sel_n : std_logic;

begin

  inv1: inv port map (in1 => sel, out1 => sel_n);

  tx0: tx port map (sel => sel_n, selnot => sel,   input => in0, output => out1);
  tx1: tx port map (sel => sel,   selnot => sel_n, input => in1, output => out1);

end structural;
