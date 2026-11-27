CREATE TABLE points_csv_ext (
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
    FIELDS TERMINATED BY ","
  )
  LOCATION (
   'original_terrain_0_0.txt'
  )
)
REJECT LIMIT UNLIMITED;
