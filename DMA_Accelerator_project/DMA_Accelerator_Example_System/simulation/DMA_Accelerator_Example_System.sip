set_global_assignment -entity "DMA_Accelerator_Example_System" -library "lib_DMA_Accelerator_Example_System" -name IP_TOOL_NAME "Qsys"
set_global_assignment -entity "DMA_Accelerator_Example_System" -library "lib_DMA_Accelerator_Example_System" -name IP_TOOL_VERSION "18.1"
set_global_assignment -entity "DMA_Accelerator_Example_System" -library "lib_DMA_Accelerator_Example_System" -name IP_TOOL_ENV "Qsys"
set_global_assignment -library "lib_DMA_Accelerator_Example_System" -name SPD_FILE [file join $::quartus(sip_path) "../DMA_Accelerator_Example_System.spd"]
set_global_assignment -library "lib_DMA_Accelerator_Example_System" -name MISC_FILE [file join $::quartus(sip_path) "../../DMA_Accelerator_Example_System.qsys"]

set_global_assignment -library "lib_DMA_Accelerator_Example_System" -name MISC_FILE [file join $::quartus(sip_path) "DMA_Accelerator_Example_System.vhd"]
set_global_assignment -library "lib_DMA_Accelerator_Example_System" -name MISC_FILE [file join $::quartus(sip_path) "dma_accelerator_example_system_rst_controller.vhd"]
set_global_assignment -library "lib_DMA_Accelerator_Example_System" -name MISC_FILE [file join $::quartus(sip_path) "dma_accelerator_example_system_rst_controller_001.vhd"]
set_global_assignment -library "lib_DMA_Accelerator_Example_System" -name MISC_FILE [file join $::quartus(sip_path) "dma_accelerator_example_system_rst_controller_002.vhd"]
