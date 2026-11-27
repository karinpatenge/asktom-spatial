--
-- Clipping the point table
--

-- Set up results table
DROP TABLE IF EXISTS lidar_points_clip PURGE;

CREATE TABLE IF NOT EXISTS lidar_points_clip AS
SELECT
  *
FROM
  lidar_points
WHERE
  0 = 1;

TRUNCATE TABLE lidar_points_clip DROP STORAGE;

-- Clip
DECLARE
  points_cursor sys_refcursor;
  TYPE points_list IS TABLE OF lidar_points%rowtype;
  points points_list;
BEGIN
  points_cursor :=
    SDO_PC_PKG.CLIP_PC_FLAT (
      geometry =>
        SDO_GEOMETRY (
          2003,
          25832,
          NULL,
          SDO_ELEM_INFO_ARRAY (1, 1003, 3),
          SDO_ORDINATE_ARRAY (
            281200, 5654100, 281300, 5654200
          )
        ),
      table_name    => 'LIDAR_POINTS',
      tolerance     => 0.000005,
      other_dim_qry => null,
      mask          => null   -- Default: mask=ANYINTERACT
    );
  LOOP
    FETCH points_cursor
      BULK COLLECT INTO points
      LIMIT 10000;
    FORALL I in 1 .. points.COUNT
      INSERT INTO lidar_points_clip VALUES points(i);
    EXIT WHEN points_cursor%NOTFOUND;
  END LOOP;
  CLOSE points_cursor;
END;
/

SELECT count(*) FROM lidar_points_clip;
