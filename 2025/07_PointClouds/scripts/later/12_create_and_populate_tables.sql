--
-- Use SQLcl to execute the script
--

-- Create tables to load Palm Beach lidar data

-- Flat table
drop table if exists lidar_input_table purge;
create table if not exists lidar_input_table (
    x                       number(38,10)           -- X coordinate
    , y                     number(38,10)           -- Y coordinate
    , z                     number(38,10)           -- Z height
    , intensity             number(38,0)            -- intensity
    , number_of_return      number(38,0)            -- number of this return
    , number_of_returns     number(38,0)            -- number of returns for given pulse
    , direction_of_scan     number(38,0)            -- direction of scan flag
    , edge_of_flight_line   number(38,0)            -- edge of flight line flag
    , classification        number(38,0)            -- classification
    , scan_angle            number(38,0)            -- scan angle
    , user_data             number(38,0)            -- user data
    , point_source_id       number(38,0)            -- point source ID
    , point_index           number(38,0)            -- the index for each point
) nologging;

create or replace view vw_lidar_input_table as
select
    '' as rid
    , x as val_d1
    , y as val_d2
    , z as val_d3
from
    lidar_input_table;

-- SDO_PC table
drop table if exists lidar_scenes_blk_01 purge;
drop table if exists lidar_scenes purge;

create table if not exists lidar_scenes (
    id number primary key
    , point_cloud sdo_pc
    , description varchar2(2000)
)
nologging;

create table if not exists lidar_scenes_blk_01 of sdo_pc_blk (
    primary key (
        obj_id, blk_id
    )
)
lob (points) store as securefile (nocache nologging);

-- SQLcl load settings
set load batch_rows 1000 batches_per_commit 1000 mapnames (X=X, Y=Y, Z=Z)
set loadformat delimited column_names off delimiter ; enclosures off

-- Load 1st data set
truncate table lidar_input_table drop storage;
load table lidar_input_table PalmBeach_PreHurricane.txt

select count(*) from lidar_input_table;

insert into lidar_scenes (
  id
  , point_cloud
  , description
) values (
    1
    , sdo_pc_pkg.init (
        basetable            => 'LIDAR_SCENES'
        , basecol            => 'POINT_CLOUD'
        , blktable           => 'LIDAR_SCENES_BLK_01'
        , ptn_params         => 'BLK_CAPACITY=10000'
        , pc_tol             => 0.05
        , pc_tot_dimensions  => 3
        , pc_extent          => sdo_geometry (
            2003
            , null
            , null
            , sdo_elem_info_array(1, 1003, 3)
            , sdo_ordinate_array(960000, 890000, 980000, 910000))
    )
    , 'Palm Beach Pre Hurricane from https://github.com/PDAL/data/tree/master/liblas'
);
commit;

--
-- Load the point cloud from the point table
-- WARNING: this takes some minutes to complete!
-- Note that this creates a spatial index on the blocks table.
--
declare
  pc sdo_pc;
begin
  -- Read PC metadata
  select point_cloud into pc
  from lidar_scenes
  where id = 1;

  -- Load the point cloud
  sdo_pc_pkg.create_pc (pc, 'VW_LIDAR_INPUT_TABLE');
end;
/
commit;

-- Load 2nd data set
truncate table lidar_input_table;
load table lidar_input_table PalmBeach_PostHurricane.txt

select count(*) from lidar_input_table;


insert into lidar_scenes (
    id
    , point_cloud
    , description
) values (
    2
    , sdo_pc_pkg.init (
        basetable            => 'LIDAR_SCENES'
        , basecol            => 'POINT_CLOUD'
        , blktable           => 'LIDAR_SCENES_BLK_01'
        , ptn_params         => 'BLK_CAPACITY=10000'
        , pc_tol             => 0.05
        , pc_tot_dimensions  => 3
        , pc_extent          => sdo_geometry (
            2003
            , null
            , null
            , sdo_elem_info_array(1, 1003, 3)
            , sdo_ordinate_array(960000, 890000, 980000, 910000))
    )
    , 'Palm Beach Post Hurricane from https://github.com/PDAL/data/tree/master/liblas'
);
commit;


declare
  pc sdo_pc;
begin
  -- Read PC metadata
  select point_cloud into pc
  from lidar_scenes
  where id = 2;

  -- Load the point cloud
  sdo_pc_pkg.create_pc (pc, 'VW_LIDAR_INPUT_TABLE');
end;
/
commit;



-- Get the extent
select
  min(val_d1) minx,
  min(val_d2) miny,
  min(val_d3) minz,
  max(val_d1) maxx,
  max(val_d2) maxy,
  max(val_d3) maxz
from
  vw_lidar_input_table;

/*
           MINX           MINY          MAXX          MAXY
_______________ ______________ _____________ _____________
   -10.20609379    -6.88900328    5.14335159    5.35696827

*/

-- SDO metadata
delete from user_sdo_geom_metadata where table_name = 'LIDAR_SCENES_BLK_01';
insert into user_sdo_geom_metadata
values (
  'LIDAR_SCENES_BLK_01',
  'BLK_EXTENT',
  sdo_dim_array(
    sdo_dim_element('X', -10.20609379, 5.14335159, 0.05),
    sdo_dim_element('Y', -6.88900328, 5.35696827, 0.05)
  )
  , null
);
commit;


---------------------------------------
-- Create difference using SDO_PC_PKG.PC_DIFFERENCE
-- Signature:
-- SDO_PC_PKG.PC_DIFFERENCE(
--      pc_table1            IN  VARCHAR2,
--      pc_column1           IN  VARCHAR2,
--      id_column1           IN  VARCHAR2,
--      id1                  IN  VARCHAR2,
--      pc_table2            IN  VARCHAR2,
--      pc_column2           IN  VARCHAR2,
--      id_column2           IN  VARCHAR2,
--      id2                  IN  VARCHAR2,
--      result_table_name    IN  VARCHAR2,
--      tol                  IN  NUMBER,
--      query_geom           IN  MDSYS.SDO_GEOMETRY DEFAULT NULL
--      )
--  DETERMINISTIC PARALLEL_ENABLE;
---------------------------------------

begin
  sdo_pc_pkg.pc_difference(
    pc_table1         =>  'LIDAR_SCENES',
    pc_column1        =>  'POINT_CLOUD',
    id_column1        =>  'ID',
    id1               =>  '1',
    pc_table2         =>  'LIDAR_SCENES',
    pc_column2        =>  'POINT_CLOUD',
    id_column2        =>  'ID',
    id2               =>  '2',
    result_table_name =>  'LIDAR_SCENES_DIFF',
    tol               =>  1,
    query_geom        =>  SDO_GEOMETRY(
                            2003,
                            null,
                            null,
                            SDO_ELEM_INFO_ARRAY(1, 1003, 3),
                            SDO_ORDINATE_ARRAY(960000.0, 890000.0, 980000.0, 910000.0)
                          )
  );
end;
/



