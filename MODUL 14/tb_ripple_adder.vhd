library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ripple_adder is
end tb_ripple_adder;

architecture sim of tb_ripple_adder is

    signal a4,  b4,  s4  : std_logic_vector(3 downto 0)  := (others => '0');
    signal a8,  b8,  s8  : std_logic_vector(7 downto 0)  := (others => '0');
    signal a16, b16, s16 : std_logic_vector(15 downto 0) := (others => '0');
    signal cin4, cin8, cin16    : std_logic := '0';
    signal cout4, cout8, cout16 : std_logic;

begin

    -- Satu entity yang sama, tiga ukuran berbeda lewat generic map
    UUT4  : entity work.ripple_adder_n generic map (N => 4)
            port map (a => a4,  b => b4,  cin => cin4,  sum => s4,  cout => cout4);
    UUT8  : entity work.ripple_adder_n generic map (N => 8)
            port map (a => a8,  b => b8,  cin => cin8,  sum => s8,  cout => cout8);
    UUT16 : entity work.ripple_adder_n generic map (N => 16)
            port map (a => a16, b => b16, cin => cin16, sum => s16, cout => cout16);

    stim : process
        variable expected : integer;
        variable c        : integer;
    begin
        ----------------------------------------------------------------
        -- BAGIAN 1: DEMO (untuk screenshot timing diagram, tiap 10 ns)
        ----------------------------------------------------------------
        -- Langkah 1: nol semua
        wait for 10 ns;

        -- Langkah 2
        a4 <= x"3";  b4 <= x"4";  cin4 <= '0';      -- 3 + 4 = 7
        a8 <= x"64"; b8 <= x"37"; cin8 <= '0';      -- 100 + 55 = 155
        a16 <= std_logic_vector(to_unsigned(1000, 16));
        b16 <= std_logic_vector(to_unsigned(2000, 16));
        cin16 <= '0';                                -- 1000 + 2000 = 3000
        wait for 10 ns;
        assert to_integer(unsigned(cout4  & s4))  = 7
            report "Demo N=4 langkah 2 SALAH" severity error;
        assert to_integer(unsigned(cout8  & s8))  = 155
            report "Demo N=8 langkah 2 SALAH" severity error;
        assert to_integer(unsigned(cout16 & s16)) = 3000
            report "Demo N=16 langkah 2 SALAH" severity error;

        -- Langkah 3: menghasilkan carry out
        a4 <= x"9";  b4 <= x"9";  cin4 <= '0';      -- 9 + 9 = 18
        a8 <= x"C8"; b8 <= x"64"; cin8 <= '0';      -- 200 + 100 = 300
        a16 <= std_logic_vector(to_unsigned(40000, 16));
        b16 <= std_logic_vector(to_unsigned(30000, 16));
        cin16 <= '0';                                -- 40000 + 30000 = 70000
        wait for 10 ns;
        assert to_integer(unsigned(cout4  & s4))  = 18
            report "Demo N=4 langkah 3 SALAH" severity error;
        assert to_integer(unsigned(cout8  & s8))  = 300
            report "Demo N=8 langkah 3 SALAH" severity error;
        assert to_integer(unsigned(cout16 & s16)) = 70000
            report "Demo N=16 langkah 3 SALAH" severity error;

        -- Langkah 4: carry merambat dari cin lewat semua bit
        a4  <= (others => '1'); b4  <= (others => '0'); cin4  <= '1';  -- 15+0+1 = 16
        a8  <= (others => '1'); b8  <= (others => '0'); cin8  <= '1';  -- 255+0+1 = 256
        a16 <= (others => '1'); b16 <= (others => '0'); cin16 <= '1';  -- 65535+0+1 = 65536
        wait for 10 ns;
        assert (cout4  = '1' and s4  = x"0")
            report "Demo carry penuh N=4 SALAH" severity error;
        assert (cout8  = '1' and s8  = x"00")
            report "Demo carry penuh N=8 SALAH" severity error;
        assert (cout16 = '1' and s16 = x"0000")
            report "Demo carry penuh N=16 SALAH" severity error;

        -- Jeda supaya akhir demo terlihat jelas
        wait for 20 ns;

        ----------------------------------------------------------------
        -- BAGIAN 2: VERIFIKASI MENYELURUH (assert)
        ----------------------------------------------------------------
        -- N = 4: semua kombinasi a, b, cin
        for i in 0 to 15 loop
            for j in 0 to 15 loop
                for k in 0 to 1 loop
                    a4 <= std_logic_vector(to_unsigned(i, 4));
                    b4 <= std_logic_vector(to_unsigned(j, 4));
                    if k = 1 then cin4 <= '1'; else cin4 <= '0'; end if;
                    wait for 1 ns;
                    expected := i + j + k;
                    assert to_integer(unsigned(cout4 & s4)) = expected
                        report "N=4 SALAH: " & integer'image(i) & "+" & integer'image(j)
                        severity error;
                end loop;
            end loop;
        end loop;

        -- N = 8: semua kombinasi a, b (cin bergantian)
        for i in 0 to 255 loop
            for j in 0 to 255 loop
                a8 <= std_logic_vector(to_unsigned(i, 8));
                b8 <= std_logic_vector(to_unsigned(j, 8));
                c := (i + j) mod 2;
                if c = 1 then cin8 <= '1'; else cin8 <= '0'; end if;
                wait for 1 ns;
                expected := i + j + c;
                assert to_integer(unsigned(cout8 & s8)) = expected
                    report "N=8 SALAH: " & integer'image(i) & "+" & integer'image(j)
                    severity error;
            end loop;
        end loop;

        -- N = 16: sampel dengan langkah
        for i in 0 to 15 loop
            for j in 0 to 15 loop
                a16 <= std_logic_vector(to_unsigned(i * 4099, 16));
                b16 <= std_logic_vector(to_unsigned(j * 4111, 16));
                c := (i + j) mod 2;
                if c = 1 then cin16 <= '1'; else cin16 <= '0'; end if;
                wait for 1 ns;
                expected := (i * 4099) + (j * 4111) + c;
                assert to_integer(unsigned(cout16 & s16)) = expected
                    report "N=16 SALAH pada i=" & integer'image(i) & " j=" & integer'image(j)
                    severity error;
            end loop;
        end loop;

        report "SIMULASI SELESAI - jika tidak ada error, semua lolos";
        wait;
    end process;

end sim;