library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library work;
use work.bcd7seg_pkg2.all;

entity tb_seg_to_bcd is
end tb_seg_to_bcd;

architecture sim of tb_seg_to_bcd is
    signal digit_in  : unsigned(3 downto 0) := (others => '0');
    signal seg_sig   : std_logic_vector(6 downto 0);
    signal digit_out : unsigned(3 downto 0);
begin

    -- BCD -> segmen -> BCD (harus kembali ke nilai semula)
    seg_sig   <= bcd_to_seg(digit_in);
    digit_out <= seg_to_bcd(seg_sig);

    stim : process
    begin
        for i in 0 to 9 loop
            digit_in <= to_unsigned(i, 4);
            wait for 10 ns;
            assert digit_out = digit_in
                report "seg_to_bcd SALAH untuk digit " & integer'image(i)
                severity error;
        end loop;

        -- Uji langsung pola segmen (tanpa lewat bcd_to_seg)
        assert seg_to_bcd("1000000") = to_unsigned(0, 4)
            report "Pola 0 SALAH" severity error;
        assert seg_to_bcd("0010000") = to_unsigned(9, 4)
            report "Pola 9 SALAH" severity error;

        report "SIMULASI SELESAI - jika tidak ada error, semua lolos";
        wait;
    end process;

end sim;