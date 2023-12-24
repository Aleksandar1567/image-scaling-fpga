-- acc_scale component

-- This module is used for accelerating compression of image, where N is compression parameter 
-- Parameter N is stored in one 8 bit register which can be accessed
-- from the CPU via Avalon-MM slave interface.
-- 
-- Input and output data are transferred as data streams using two Avalon-ST interfaces.
-- For input Avalon-ST sink interface with 8-bit datapath and readyLatency 0 is used.
-- Output 8-bit wide is transmitted trough Avalon-ST source interface 8-bit wide with readyLatency 0.

--Author: Group 15
--Institution/Company: University of Belgrade, School of Electrical Engineering
--Created: 20.12.2023.
--Last modified: 

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity acc_scale is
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
end entity acc_scale;

architecture rtl of acc_scale is
	constant N_ADDR : std_logic := '0';
	constant SCALING_FACTOR : integer := 2; -- later it would be as input
	constant DIRECTION : integer := 0; -- later it would be as input, 0 - decreasing 
	                                                                --1 - increasing
	constant IMAGE_WIDTH : integer := 32; -- later it would be as input
	constant IMAGE_HEIGHT : integer := 32; -- later it would be as input
	
	signal read_out_mux : std_logic_vector(7 downto 0);
	
	type state is (wait_input, -- waiting for input data, no valid data in output register, no valid data in input register
				process_input, -- waiting for input to be processed, valid data in input register, no valid data in output register
				  wait_output, -- waiting for someone to receive data from output register, valid data in output register, no valid data in input register
	  wait_output_and_process, -- waiting for someone to receive data from output register, valid data in output register, valid data in input register
	             full_process); -- in this state in each clock new data is written in input register, and new output data is written in output register
	
	signal current_state, next_state : state;

	signal input_sample : unsigned(7 downto 0);
	signal output_sample : unsigned(7 downto 0);
	signal int_asi_in_ready : std_logic;
	signal count_N : integer := 0; -- signal koji govori da se svaki N-ti odbirak odbacuje
	signal flag_N : std_logic := '0'; -- signal koji govori kada se odbacuje N-ti odbirak, 
	-- moram kontrolisati i asi_in_ready koji je na 0 a i aso_out_valid je na 0
	signal flag_hold : std_logic := '0';
begin

	process_sample : process(clk, reset)
	begin
		if (reset = '1') then
			output_sample <= x"EF";
		elsif (rising_edge(clk)) then
-- New data can be written in output register only when there is no valid data in output register, or the last data is successfully sent to the output.
-- In process_inupt state there is no pending data in output register and it can be safely overwritten.
-- In full_process and wait_output_and_process states there is pending data in output register which can't be overwritten. Activation of ready signal on
-- output streaming interface signals that this data is successfully sent and so the output register can be overwritten with the new data.
-- In wait_input and wait_output states there is no valid data in the input register which should be processed.
			if (((current_state = process_input) or ((current_state = full_process or current_state = wait_output_and_process) and 
			aso_out_ready = '1'))) then
				output_sample <= input_sample;
			end if;
		end if;
	end process;
	
	aso_out_data <= std_logic_vector(output_sample);

	read_sample : process(clk, reset)
	begin
		if (reset = '1') then
			input_sample <= x"00";
		elsif (rising_edge(clk)) then
			
			if (int_asi_in_ready = '1' and asi_in_valid = '1') then
				input_sample <= unsigned(asi_in_data);
				flag_N <= '1';
			else 
				flag_N <= '0';
			end if;
		end if;
	end process;
	
	
	control_fsm: process(clk, reset)
	begin
		if (reset = '1') then
			current_state <= wait_input;
		elsif (rising_edge(clk)) then
			current_state <= next_state;
		end if;
	end process;
	
	counter_process : process(clk)
	begin
		if (reset = '1') then
			count_N <= 0;
		elsif (rising_edge(clk)) then
			if (flag_N = '1') then
				if ((count_N - SCALING_FACTOR) = 0) then
					count_N <= 1;
				else
					count_N <= count_N + 1;
				end if;
			end if;
		end if;
	end process;
	streaming_protocol: process(current_state, asi_in_valid, aso_out_ready)
	begin
		case current_state is

			when wait_input =>
				int_asi_in_ready <= '1';
				aso_out_valid <= '0';
				
				if (asi_in_valid = '1') then
					next_state <= process_input;
				else
					next_state <= wait_input;
				end if;

			when process_input =>
				int_asi_in_ready <= '1';
				aso_out_valid <= '0';
				
				if (asi_in_valid = '1') then
					next_state <= full_process;
				else
					next_state <= wait_output;
				end if;
				
			when wait_output =>
				int_asi_in_ready <= '1';
				aso_out_valid <= '1';

				if (aso_out_ready = '1') then
					if (asi_in_valid = '1') then
						next_state <= process_input;
					else
						next_state <= wait_input;
					end if;
				else
			      if	(asi_in_valid = '1') then
						next_state <= wait_output_and_process;
					else
						next_state <= wait_output;
					end if;
				end if;
			
			when full_process =>
				aso_out_valid <= '1';
				int_asi_in_ready <= '1';

				if (aso_out_ready = '1' and asi_in_valid = '1') then
					next_state <= full_process;
				elsif (aso_out_ready = '1' and asi_in_valid = '0') then
					next_state <= wait_output;
				else
					int_asi_in_ready <= '0';
					next_state <= wait_output_and_process;
				end if;
				
			when wait_output_and_process =>
				int_asi_in_ready <= '0';
				aso_out_valid <= '1';

				if (aso_out_ready = '1') then
					if (asi_in_valid = '1') then
						int_asi_in_ready <= '1';
						next_state <= full_process;
					else
						next_state <= wait_output;
					end if;
				else
					next_state <= wait_output_and_process;
				end if;		
		end case;
				
	end process;
	
	asi_in_ready <= int_asi_in_ready;
    
end architecture rtl; -- of acc_scale
