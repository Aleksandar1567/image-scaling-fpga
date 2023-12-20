/**************************************************************************************
* Author - Group 15 (based on Altera's example)                             *
* Date - 20/12/2023                                                                   *
                                                                               *
                   *
***************************************************************************************/
#include "stdio.h"
#include "stdlib.h"
#include "altera_avalon_sgdma.h"
#include "altera_avalon_sgdma_regs.h"
#include "alt_types.h"
#include "altera_avalon_performance_counter.h"
#include "system.h"
#include "sys/alt_cache.h"
#include "includes_and_settings.h"  // setup is located in this file


int main()
{
	FILE *fp;
	alt_u8 *input_image, *output_image;
	alt_u16 i, j, i_scaled, j_scaled;
	alt_u8 imageName[100];
	int scaling_param, direction_param;
	alt_u32 height_input, width_input, height_output, width_output;;

	printf("Hello from Nios II!\n");

	while(1)
	{

		/*Get image name*/
		printf("Enter the image name for input: ");
		scanf("%s", imageName);

		/*Get scaling parameter*/
		printf("Enter the scaling parameter (1, 2, 3, or 4): ");
		scanf("%d", &scaling_param);

		/*Get resolution direction parameter*/
		printf("Enter the resolution direction parameter (0 or 1): ");
		printf("0 - decreasing resolution 1 - increasing resoulution");
		scanf("%d", &direction_param);

		/*/mnt/host/lena128.bin*/
		fp = fopen(imageName, "rb");
		/*First read width and height of image*/
		fread(&height_input, sizeof(alt_u32), 1, fp);
		fread(&width_input, sizeof(alt_u32), 1, fp);

		/*Allocate memory space for input image buffers*/
		input_image = (alt_u8*) malloc(height_input*width_input);
		fread(input_image, 1, height_input*width_input, fp);
		fclose(fp);
		printf("\nReading input done\n");

		if (direction_param == 1){
			/*Increasing resolution*/
			width_output = (alt_u16)(width_input*scaling_param);
			height_output = (alt_u16)(height_input*scaling_param);
			output_image = (alt_u8*) malloc(width_output*height_output);
		}
		else if(direction_param == 0){
			/*Decreasing resolution*/
			if (scaling_param == 1 || scaling_param == 2 || scaling_param == 4){
				width_output = (alt_u16)(width_input>>scaling_param);
				height_output = (alt_u16)(height_input>>scaling_param);

			}
			else if (scaling_param == 3){
				width_output = (alt_u16)((width_input>>scaling_param) + 1);
				height_output = (alt_u16)((height_input>>scaling_param) + 1);
			}
			output_image = (alt_u8*) malloc(width_output*height_output);
		}
		printf("\nAllocating output memory done\n");

		/*Processing loop*/
		for (i = 0; i< height_input+direction_param*(scaling_param-1)*height_input; i++)
		{
			for (j = 0; j< width_input+direction_param*(scaling_param-1)*width_input; j++)
			{

				if (direction_param == 1){
					/*Increasing resolution*/
					i_scaled = (alt_u16)(i/scaling_param);
					j_scaled = (alt_u16)(j/scaling_param);
					output_image[i*width_output+j] = input_image[i_scaled*width_input+j_scaled];
				}
				else if(direction_param == 0){
					/*Decreasing resolution*/
					i_scaled = (alt_u16)(i/scaling_param);
					j_scaled = (alt_u16)(j/scaling_param);
					output_image[i_scaled*width_output+j_scaled] = input_image[i*width_input+j];
				}
			j+=(direction_param == 0)*(scaling_param-1);
			}
		i+=(direction_param == 0)*(scaling_param-1);
		}

		printf("\nProcessing done\n");
		sprintf(imageName, "/mnt/host/lena%ld.bin", width_output);
		/*Open output file and write result from output buffer to the output file*/
		fp = fopen(imageName, "wb");
		/*First write width and height of image*/
		fwrite(&width_output, sizeof(alt_u32), 1, fp);
		fwrite(&height_output, sizeof(alt_u32), 1, fp);


		fwrite(output_image, 1, width_output*height_output, fp);

		fclose(fp);


		printf("\nWriting output done\n");

		/*Clean memory*/
		free(input_image);
		free(output_image);

		printf("\nFinished\n");
	}


	printf("Exiting...%c", 4); // 4 will terminate the console

	return 0;
}
