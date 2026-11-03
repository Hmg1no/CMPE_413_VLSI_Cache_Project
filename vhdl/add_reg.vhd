-- Entity: add_reg
-- Architecture: structural 
-- Author: Cary Gerhardt
-- Created: 10/29/2026
-- Decription: 6-bit address register for CPU data path.  Built from 6 instances of 1-bit register (reg).


library std;
library IEEE;
use IEEE.std_logic_1164.all;

entity add_reg is
    port(

        addr_d : in std_logic_vector(5 downto 0);
        load : in std_logic;
        clk : in std_logic;
        reset : in std_logic;
        addr_q : out std_logic_vector(5 downto 0)

    );

end add_reg;

architecture structural of add_reg is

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
    reg0: reg port map(d => addr_d(0), load => load, clk => clk, rst_n => rst_n, q => addr_q(0));
    reg1: reg port map(d => addr_d(1), load => load, clk => clk, rst_n => rst_n, q => addr_q(1));
    reg2: reg port map(d => addr_d(2), load => load, clk => clk, rst_n => rst_n, q => addr_q(2));
    reg3: reg port map(d => addr_d(3), load => load, clk => clk, rst_n => rst_n, q => addr_q(3));
    reg4: reg port map(d => addr_d(4), load => load, clk => clk, rst_n => rst_n, q => addr_q(4));
    reg5: reg port map(d => addr_d(5), load => load, clk => clk, rst_n => rst_n, q => addr_q(5));

end structural;