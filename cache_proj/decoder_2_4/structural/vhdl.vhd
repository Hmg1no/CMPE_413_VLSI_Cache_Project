-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
<<<<<<< HEAD
-- on Tue Nov  3 11:06:27 2026
=======
-- on Fri Nov  6 14:38:40 2026
>>>>>>> 27ccd6f8a03383d7b0034187a01412655460b99f


architecture structural of decoder_2_4 is

    component inv
        port(
            in1: in std_logic;
            out1: out std_logic
        );
    end component;

    component and_3
        port(
            in1 : in std_logic;
            in2: in std_logic;
            in3: in std_logic;
            out1: out std_logic
        );
    end component;

    for all: inv use entity work.inv(structural);
    for all: and_3 use entity work.and_3(structural);

    signal sel0_n,sel1_n: std_logic;

begin
    -- Select Lines for inverter
    inv0: inv port map(in1 => dec_sel(0), out1 => sel0_n);
    inv1: inv port map(in1 => dec_sel(1), out1 => sel1_n);

    -- Decoding Block select operations

    --Block 0 : y0 = ~(dec_sel1) & ~(dec_sel0) & enable
    --Block 1: y1 = ~(dec_sel1) & (dec_sel0) & enable
    --Block 2: y2 = (dec_sel1) & ~(dec_sel0) & enable
    --Block 3: y3 = (dec_sel1) & (dec_sel0) & enable

    y0: and_3 port map(in1 => sel1_n, in2 => sel0_n, in3 => enable, out1 => y_out(0));
    y1: and_3 port map(in1 => sel1_n, in2 => dec_sel(0), in3 => enable, out1 => y_out(1));
    y2: and_3 port map(in1 => dec_sel(1), in2 => sel0_n, in3 => enable, out1 => y_out(2));
    y3: and_3 port map(in1 => dec_sel(1), in2 => dec_sel(0), in3 => enable, out1 => y_out(3));

end structural; 
