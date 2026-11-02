-- Entity: chip
-- Architecture : structural
-- Author: Cary Gerhardt
-- Created On: 10/29/2026
--

library STD;
library IEEE;
use IEEE.std_logic_1164.all;

entity chip is
    port(
        cpu_add : in std_logic_vector(5 downto 0);
        cpu_data : inout std_logic_vector(7 downto 0);
        cpu_rd_wrn : in std_logic;
        start : in std_logic;
        clk : in std_logic;
        reset : in std_logic;
        mem_data : in std_logic_vector(7 downto 0);
        Vdd : in std_logic;
        Gnd : in std_logic;
        busy : out std_logic;
        mem_en : out std_logic;
        mem_add : out std_logic_vector(5 downto 0)
    );
end chip;

architecture structural of chip is

    component reg
        port(
            d : in std_logic;
            load : in std_logic;
            clk : in std_logic;
            rst_n : in std_logic;
            q : out std_logic
        );
    end component;

    component add_reg
        port(
            addr_d : in std_logic_vector(5 downto 0);
            load : in std_logic;
            clk : in std_logic;
            reset : in std_logic;
            addr_q : out std_logic_vector(5 downto 0)
        );
    end component;

    component data_reg
        port(
            data_d : in std_logic_vector(7 downto 0);
            load : in std_logic;
            clk : in std_logic;
            reset : in std_logic;
            data_q : out std_logic_vector(7 downto 0)
        );
    end component;

    component cache_array
        port(
            wr_data : in std_logic_vector(7 downto 0);
            byte_sel : in std_logic_vector(1 downto 0);
            blk_sel : in std_logic_vector(1 downto 0);
            data_rd_wrn : in std_logic;
            tag_in : in std_logic_vector(1 downto 0);
            tag_rd_wrn : in std_logic;
            valid_in : in std_logic;
            valid_rd_wrn : in std_logic;
            rst : in std_logic;
            dec_en : in std_logic;
            r_data : out std_logic_vector(7 downto 0);
            tag_out : out std_logic_vector(1 downto 0);
            valid_out : out std_logic
        );
    end component;

    component mem_addr_latch
        port(
            addr_d : in std_logic_vector(3 downto 0);
            mem_en : in std_logic;
            gnd : in std_logic;
            addr_q : out std_logic_vector(5 downto 0)
        );
    end component;

    component mux2_8
        port(
            in0 : in std_logic_vector(7 downto 0);
            in1 : in std_logic_vector(7 downto 0);
            sel : in std_logic;
            out1 : out std_logic_vector(7 downto 0)
        );
    end component;

    component cache_FSM
        port(
            clk : in std_logic;
            reset : in std_logic;
            start : in std_logic;
            rd_wr : in std_logic;
            hit : in std_logic;
            wait_6 : in std_logic;
            busy : out std_logic;
            in_latch : out std_logic;
            out_latch : out std_logic;
            out_en : out std_logic;
            mem_en : out std_logic;
            mux_sel : out std_logic;
            wr_next : out std_logic;
            cnt_en : out std_logic
        );
    end component;

    component counter_4
        port(
            clk : in std_logic;
            reset : in std_logic;
            cnt_en : in std_logic;
            cnt : out std_logic_vector(3 downto 0);
            wait_6 : out std_logic
        );
    end component;

    component decoder_2_4
        port(
            dec_sel : in std_logic_vector(1 downto 0);
            enable : in std_logic;
            y_out : out std_logic_vector(3 downto 0)
        );
    end component;

    component hit_miss
        port(
            cpu_tag : in std_logic_vector(1 downto 0);
            cache_tag : in std_logic_vector(1 downto 0);
            valid : in std_logic;
            hit : out std_logic
        );
    end component;

    component mux_2_1
        port(
            in0 : in std_logic;
            in1 : in std_logic;
            sel : in std_logic;
            out1 : out std_logic
        );
    end component;

    component inv
        port(
            in1  : in  std_logic; 
            out1 : out std_logic
        );
    end component;

    component and_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;

    component cpu_data_latch
        port(
            data_d : in std_logic_vector(7 downto 0);
            cpu_en : in std_logic;
            data_q : out std_logic_vector(7 downto 0)
        );
    end component;

    component tx
    port (
        sel    : in  std_logic;
        selnot : in  std_logic;
        input  : in  std_logic;
        output : out std_logic);
    end component;

    component nor_2
        port(
            in1 : in std_logic;
            in2 : in std_logic;
            out1 : out std_logic
        );
    end component;


    for all : add_reg use entity work.add_reg(structural);
    for all : data_reg use entity work.data_reg(structural);
    for all : cache_array use entity work.cache_array(structural);
    for all : counter_4 use entity work.counter_4(structural);
    for all : mem_addr_latch use entity work.mem_addr_latch(structural);
    for all : mux2_8 use entity work.mux2_8(structural);
    for all : cache_FSM use entity work.cache_FSM(structural);
    for all : hit_miss use entity work.hit_miss(structural);
    for all : mux_2_1 use entity work.mux_2_1(structural);
    for all : inv use entity work.inv(structural);
    for all : and_2 use entity work.and_2(structural);
    for all : cpu_data_latch use entity work.cpu_data_latch(structural);
    for all : tx  use entity work.tx(structural);
    for all : nor_2 use entity work.nor_2(structural);

    signal addr_q : std_logic_vector(5 downto 0);
    signal data_q : std_logic_vector(7 downto 0);

    signal in_latch, out_latch, out_en, mux_sel, wr_next, cnt_en, mem_en_fsm : std_logic;
    signal cnt : std_logic_vector(3 downto 0);
    signal wait_6 : std_logic;

    signal wr_data, r_data : std_logic_vector(7 downto 0);
    signal byte_sel, tag_out : std_logic_vector(1 downto 0);
    signal valid_out, data_rd_wrn, tag_rd_wrn, valid_rd_wrn, valid_in : std_logic;
    signal hit : std_logic;

    signal out_data : std_logic_vector(7 downto 0);
    signal out_en_n : std_logic;

    signal tag_wr : std_logic;

begin

    
    add_reg1: add_reg port map(addr_d => cpu_add, load => in_latch, clk => clk, reset => reset, addr_q => addr_q);
    data_reg1: data_reg port map(data_d => cpu_data, load => in_latch, clk => clk, reset => reset, data_q => data_q);

    
    fsm: cache_FSM port map(clk => clk, reset => reset, start => start, rd_wr => cpu_rd_wrn, hit => hit,
                            wait_6 => wait_6, busy => busy, in_latch => in_latch, out_latch => out_latch,
                            out_en => out_en, mem_en => mem_en_fsm, mux_sel => mux_sel, wr_next => wr_next,
                            cnt_en => cnt_en);

    cnt4: counter_4 port map(clk => clk, reset => reset, cnt_en => cnt_en, cnt => cnt, wait_6 => wait_6);

    

    byte_mux0: mux_2_1 port map(in0 => addr_q(0), in1 => cnt(1), sel => mux_sel, out1 => byte_sel(0));
    byte_mux1: mux_2_1 port map(in0 => addr_q(1), in1 => cnt(2), sel => mux_sel, out1 => byte_sel(1));

    
    data_mux: mux2_8 port map(in0 => data_q, in1 => mem_data, sel => mux_sel, out1 => wr_data);

    inv_data_rw: inv port map(in1 => wr_next, out1 => data_rd_wrn);
    and_tag_wr: and_2 port map(in1 => wr_next, in2 => mux_sel, out1 => tag_wr);
    inv_tag_rw: inv port map(in1 => tag_wr, out1 => tag_rd_wrn);
    nor_valid_rw: nor_2 port map(in1 => tag_wr, in2 => reset, out1 => valid_rd_wrn);
    
    valid_in <= mux_sel;


    cache: cache_array port map(wr_data => wr_data, byte_sel => byte_sel, blk_sel => addr_q(3 downto 2),
                                data_rd_wrn => data_rd_wrn, tag_in => addr_q(5 downto 4), tag_rd_wrn => tag_rd_wrn,
                                valid_in => valid_in, valid_rd_wrn => valid_rd_wrn, rst => reset, dec_en => Vdd,
                                r_data => r_data, tag_out => tag_out, valid_out => valid_out);

    hm: hit_miss port map(cpu_tag => addr_q(5 downto 4), cache_tag => tag_out, valid => valid_out, hit => hit);

    
        
    -- Output Enable for CPU Data
    out_reg: cpu_data_latch port map(data_d => r_data, cpu_en => out_latch, data_q => out_data);
    inv_out_en: inv port map(in1 => out_en, out1 => out_en_n);
    tx0: tx port map(sel => out_en, selnot => out_en_n, input => out_data(0), output => cpu_data(0));
    tx1: tx port map(sel => out_en, selnot => out_en_n, input => out_data(1), output => cpu_data(1));
    tx2: tx port map(sel => out_en, selnot => out_en_n, input => out_data(2), output => cpu_data(2));
    tx3: tx port map(sel => out_en, selnot => out_en_n, input => out_data(3), output => cpu_data(3));
    tx4: tx port map(sel => out_en, selnot => out_en_n, input => out_data(4), output => cpu_data(4));
    tx5: tx port map(sel => out_en, selnot => out_en_n, input => out_data(5), output => cpu_data(5));
    tx6: tx port map(sel => out_en, selnot => out_en_n, input => out_data(6), output => cpu_data(6));
    tx7: tx port map(sel => out_en, selnot => out_en_n, input => out_data(7), output => cpu_data(7));


    m_addr: mem_addr_latch port map(addr_d => addr_q(5 downto 2), mem_en => mem_en_fsm, gnd => Gnd, addr_q => mem_add);
    mem_en <= mem_en_fsm;

    
end structural;