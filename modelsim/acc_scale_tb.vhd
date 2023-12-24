library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use ieee.math_real.all;
use std.textio.all;

entity acc_scale_tb is
--  Port ( );
end acc_scale_tb;

architecture Behavioral of acc_scale_tb is
    constant C_CLK_PERIOD: time := 8 ns;
    component acc_scale is
        port (
            reset                  : in  std_logic                     := '0';             --  reset.reset
            clk                    : in  std_logic                     := '0';             --  clock.clk
            asi_in_data            : in  std_logic_vector(7 downto 0)  := (others => '0'); --     in.data
            asi_in_ready           : out std_logic;                                        --       .ready
            asi_in_valid           : in  std_logic                     := '0';             --       .valid
            aso_out_data           : out std_logic_vector(7 downto 0);                     --    out.data
            aso_out_ready          : in  std_logic                     := '0';             --       .ready
            aso_out_valid          : out std_logic                                         --       .valid
        );
    end component;
    -- Signals
    signal reset        : std_logic := '0';
    signal clk          : std_logic := '0';
    signal asi_in_data  : std_logic_vector(7 downto 0);
    signal asi_in_ready : std_logic;
    signal asi_in_valid : std_logic := '0';
    signal aso_out_data : std_logic_vector(7 downto 0);
    signal aso_out_ready: std_logic := '0';
    signal aso_out_valid: std_logic;
	signal flag_za_output : std_logic :='0';
	
	file my_input : TEXT open READ_MODE is "C:\Users\aleks\Desktop\Workspace_ALTERA\projekat\lena32.txt";  
    file my_output : TEXT open WRITE_MODE is "C:\Users\aleks\Desktop\Workspace_ALTERA\projekat\lena32_out.txt"; 

begin

-- Instantiate the linear function accelerator
  DUT : acc_scale
    port map (
      reset                  => reset,
      clk                    => clk,
      asi_in_data            => asi_in_data,
      asi_in_ready           => asi_in_ready,
      asi_in_valid           => asi_in_valid,
      aso_out_data           => aso_out_data,
      aso_out_ready          => aso_out_ready,
      aso_out_valid          => aso_out_valid
    );
    clk <= not clk after C_CLK_PERIOD/2;
    
	reset <= '1', '0' after 1*C_CLK_PERIOD; 
	asi_in_valid <= '0', '1' after 2*C_CLK_PERIOD , '0' after 40*C_CLK_PERIOD; 
	aso_out_ready <= '0', '1' after 2*C_CLK_PERIOD , '0' after 40*C_CLK_PERIOD; 
	
	
	
	process(clk)  
        variable my_input_line : LINE;  
        variable input1: integer;  
		variable guard : integer := 0;
    begin  
  	if (reset = '1') then
		asi_in_data <= (others => '0');
        elsif (rising_edge(clk)) then
			if (asi_in_valid = '1' and aso_out_ready ='1') then       
				if (guard = 0) then
					readline(my_input, my_input_line); 
					guard := guard + 1;
				else 
					if (guard = 33) then
						guard := 0;
					else
						read(my_input_line,input1);
						guard := guard + 1;
						asi_in_data <= std_logic_vector(to_unsigned(input1, 8)); 
						flag_za_output <='1';
						
						
					end if;
				end if;
				
			end if;
			
        end if;  
    end process;   
	 process(clk)  
        variable my_output_line : LINE;  
        variable input1: integer;  
		variable guard : integer := 0;
    begin  
	if (aso_out_ready  = '0' and reset ='0') then
		writeline(my_output,my_output_line); 
		write (my_output_line, string'("."));
        elsif (falling_edge(clk) and aso_out_ready  = '1' and flag_za_output = '1')then  
			
					if (guard = 33) then
						writeline(my_output,my_output_line); 
						guard := 0;
					else
						guard := guard + 1;
						write(my_output_line, to_integer(unsigned(aso_out_data)));
						write (my_output_line, string'(" "));
						
					end if;
			
        end if;  
    end process;   
end Behavioral;


