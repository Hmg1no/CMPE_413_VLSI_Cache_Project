-- Created by @(#)$CDS: vhdlin version IC23.1-64b 06/21/2023 09:20 (cpgbld16) $
-- on Tue Nov  3 11:06:41 2026


architecture structural of data_reg is

    component reg
        port(
            d : in std_logic;
            load : in std_logic;
            clk : in std_logic;
            rst_n : in std_logic;
            q : out std_logic
        );
    end component;

    component inv
        port(
            in1 : in std_logic;
            out1 : out std_logic
        );
    end component;

    for all: reg use entity work.reg(structural);
    for all: inv use entity work.inv(structural);

    signal rst_n : std_logic;

begin

    inv1: inv port map(in1 => reset, out1 => rst_n);
    reg0: reg port map(d => data_d(0), load => load, clk => clk, rst_n => rst_n, q => data_q(0));
    reg1: reg port map(d => data_d(1), load => load, clk => clk, rst_n => rst_n, q => data_q(1));
    reg2: reg port map(d => data_d(2), load => load, clk => clk, rst_n => rst_n, q => data_q(2));
    reg3: reg port map(d => data_d(3), load => load, clk => clk, rst_n => rst_n, q => data_q(3));
    reg4: reg port map(d => data_d(4), load => load, clk => clk, rst_n => rst_n, q => data_q(4));
    reg5: reg port map(d => data_d(5), load => load, clk => clk, rst_n => rst_n, q => data_q(5));
    reg6: reg port map(d => data_d(6), load => load, clk => clk, rst_n => rst_n, q => data_q(6));
    reg7: reg port map(d => data_d(7), load => load, clk => clk, rst_n => rst_n, q => data_q(7));

end structural;