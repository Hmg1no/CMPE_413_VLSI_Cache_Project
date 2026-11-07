-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:03:39 2026


architecture structural of xnor_2 is

begin

  out1 <= not (in1 xor in2);

end structural;
