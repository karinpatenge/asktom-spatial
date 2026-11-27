drop table points_las_ext;

CREATE TABLE points_las_ext (
  x         NUMBER,
  y         NUMBER,
  z         NUMBER,
  intensity NUMBER,
  returnval NUMBER,
  red       NUMBER,
  green     NUMBER,
  blue      NUMBER
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY las_data_dir
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY NEWLINE
    PREPROCESSOR 'las2txt.sh'
    FIELDS TERMINATED BY ","
 )
  LOCATION (
    'original_terrain_0_0.las'  
  )
)
REJECT LIMIT UNLIMITED;