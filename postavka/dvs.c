#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>

int main()
{
	FILE *fp;

	unsigned char *input_image, *output_image;
	unsigned int i, j, i_scaled, j_scaled;
	char imageName[100];
	int scaling_param, direction_param;
	uint32_t height_input, width_input;
	printf("Hello from Nios II!\n");
	uint32_t height_output, width_output;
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
        fread(&height_input, sizeof(uint32_t), 1, fp);
		fread(&width_input, sizeof(uint32_t), 1, fp);
	
		/*Allocate memory space for input image buffers*/
		input_image = (unsigned char*) malloc(height_input*width_input);
		fread(input_image, 1, height_input*width_input, fp);
		fclose(fp);
		printf("\nReading input done\n");

		if (direction_param == 1){
			/*Increasing resolution*/
			width_output = (uint32_t)(width_input*scaling_param);
			height_output = (uint32_t)(height_input*scaling_param);
			output_image = (unsigned char*) malloc(width_output*height_output);
		}
		else if(direction_param == 0){
			/*Decreasing resolution*/
			width_output = (uint32_t)((double)width_input/scaling_param+0.5);
			height_output = (uint32_t)((double)height_input/scaling_param+0.5);
			output_image = (unsigned char*) malloc(width_output*height_output);
		}
		printf("\nAllocating output memory done\n");

		/*Processing loop*/
		for (i = 0; i< height_input+direction_param*(scaling_param-1)*height_input; i++)
		{
			for (j = 0; j< width_input+direction_param*(scaling_param-1)*width_input; j++)
			{
				
				if (direction_param == 1){
					/*Increasing resolution*/
					i_scaled = (int)(i/scaling_param);
        			j_scaled = (int)(j/scaling_param);
					output_image[i*width_output+j] = input_image[i_scaled*width_input+j_scaled];
				}
				else if(direction_param == 0){
					/*Decreasing resolution*/
					i_scaled = (int)(i/scaling_param);
        			j_scaled = (int)(j/scaling_param);
					output_image[i_scaled*width_output+j_scaled] = input_image[i*width_input+j];
				}
			j+=(direction_param == 0)*(scaling_param-1);
			}
		i+=(direction_param == 0)*(scaling_param-1);
		}

		printf("\nProcessing done\n");
		sprintf(imageName, "lena%d.bin", width_output);
		/*Open output file and write result from output buffer to the output file*/
		fp = fopen(imageName, "wb");
		/*First write width and height of image*/
		fwrite(&width_output, sizeof(uint32_t), 1, fp);
        fwrite(&height_output, sizeof(uint32_t), 1, fp);

		
		fwrite(output_image, 1, width_output*height_output, fp);
		
		fclose(fp);


		printf("\nWriting output done\n");

		/*Clean memory*/
		free(input_image);
		free(output_image);

		printf("\nFinished\n");
	}
	return 0;
}
