CREATE TABLE points 
   NOLOGGING 
   PARALLEL
AS 
SELECT x,y,z, intensity, returnval, red, green, blue
FROM points_las_ext;
