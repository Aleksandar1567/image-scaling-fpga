#include "stdio.h"
#include "stdlib.h"
#include "io.h"
#include "alt_types.h"
#include "altera_avalon_sgdma.h"


/**********************************************************************************
 * This function is called with double pointers so that it can modify (allocate)  *
 * the regions in memory to be pointed at. The easiest way to call this function  *
 * is to pass in single pointers by reference (thereby creating double pointers). *
 *                                                                                *
 * Since the descriptor masters are 256 bits wide (32 bytes) we must ensure that  *
 * all descriptors are located on 32 byte boundaries. This function will allocate *
 * enough space for one additional descriptor and slide the pointer from the      *
 * beginning until it is on a 32 byte boundary. Malloc can only provide 8 byte    *
 * alignment so without a custom memory allocation library this step is necessary *
 *                                                                                *
 * Returns 0 for success, 1 for failure.                                           *
 **********************************************************************************/
alt_u32 create_descriptors_m2m(alt_sgdma_descriptor ** m2m_descriptors_p,
                      alt_sgdma_descriptor ** m2m_descriptors_copy_p,
                      alt_u8 ** input_buffers,
                      alt_u8 ** output_buffers,
                      alt_u16 * buffer_lengths,
                      alt_u32 number_of_buffers)
{
  /* Allocate some big buffers to hold all descriptors which will slide until
   * the first 32 byte boundary is found */
  void * temp_ptr;
  alt_u16 buffer_counter;
  alt_sgdma_descriptor *m2m_descriptors;


/**************************************************************
   * Allocation of the transmit descriptors                   *
   * - First allocate a large buffer to the temporary pointer *
   * - Second check for successful memory allocation          *
   * - Third put this memory location into the pointer copy   *
   *   to be freed before the program exits                   *
   * - Forth slide the temporary pointer until it lies on a 32*
   *   byte boundary (descriptor master is 256 bits wide)     *
   ************************************************************/
  temp_ptr = malloc((number_of_buffers + 2) * ALTERA_AVALON_SGDMA_DESCRIPTOR_SIZE);
  if(temp_ptr == NULL)
  {
    printf("Failed to allocate memory for the m2m descriptors\n");
    return 1;
  }
  *m2m_descriptors_copy_p = (alt_sgdma_descriptor *)temp_ptr;

  while((((alt_u32)temp_ptr) % ALTERA_AVALON_SGDMA_DESCRIPTOR_SIZE) != 0)
  {
    temp_ptr++;  // slide the pointer until 32 byte boundary is found
  }

  m2m_descriptors = (alt_sgdma_descriptor *)temp_ptr;

  *m2m_descriptors_p = m2m_descriptors;
/**************************************************************/


  /* Clear out the null descriptor owned by hardware bit.  These locations
   * came from the heap so we don't know what state the bytes are in (owned bit could be high).*/
  m2m_descriptors[number_of_buffers].control = 0;

  for(buffer_counter = 0; buffer_counter < number_of_buffers; buffer_counter++)
  {
	  /* This will create a descriptor that is capable of transmitting data from an Avalon-MM buffer
	   * to a packet enabled Avalon-ST FIFO component */
	  alt_avalon_sgdma_construct_mem_to_mem_desc(&m2m_descriptors[buffer_counter],  // current descriptor pointer
                                                	&m2m_descriptors[buffer_counter+1], // next descriptor pointer
                                                	(alt_u32*)input_buffers[buffer_counter],  // read buffer location
													(alt_u32*)output_buffers[buffer_counter], // write buffer location
                                                	(alt_u16)buffer_lengths[buffer_counter],  // length of the buffer
                                                	0, // read fixed,
                                                	0);  // write fixed



}
  return 0;  // no failures in allocation
}
