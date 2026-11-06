-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Thu Nov  5 19:58:44 2026


architecture structural of xnor_2 is

begin

  out1 <= not (in1 xor in2);

end structural;
