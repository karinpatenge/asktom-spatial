/***************************************************************************************************************
 * Data source laz files: https://github.com/PDAL/data/tree/master/liblas
 * Convert .laz to text using LAStools
 **************************************************************************************************************/

las2txt64 -i ../../data/pc/PalmBeach_PreHurricane.laz -o ../../data/pc/PalmBeach_PreHurricane.txt -parse xyzirndecaupM -sep semicolon
las2txt64 -i ../../data/pc/PalmBeach_PostHurricane.laz -o ../../data/pc/PalmBeach_PostHurricane.txt -parse xyzirndecaupM -sep semicolon
