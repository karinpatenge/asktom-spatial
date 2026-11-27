# WMTS Setup

## Prerequisites

Raster data need to have a spatial index

```sql
UPDATE raster_images r SET r.GEORASTER.SPATIALEXTENT = SDO_GEOR.generateSpatialExtent(GEORASTER);
COMMIT;
```

```sql
INSERT INTO USER_SDO_GEOM_METADATA (
  TABLE_NAME,
  COLUMN_NAME,
  DIMINFO,
  SRID
)
VALUES (
  'raster_images',
  'GEORASTER.SPATIALEXTENT',
  SDO_DIM_ARRAY(
    SDO_DIM_ELEMENT('x', -180.0, 180.0, 1),
    SDO_DIM_ELEMENT('y', -90.0, 90.0, 1)
  ),
  4326
);
COMMIT;
```

## Register a data source

Example for an ADB data source using the wallet.

```xml
  <map_data_source name="cloud_ds_no_proxy"
                   wallet_zip_file="/home/opc/wallets/Wallet_ASKTOM23ai.zip"
                   user="ASKTOMUSER"
                   password="$[SMVCOM]6$6JUU6/UvUmmvYn+vCIa0kJp4z8qstmQVtjB8eCy7kJ33CwsFAQAAABBAAIAQJwAALzIjEomGTOjCC2AeH2MHLvqWwcMnCaZVrp/q9Y="
                   service="asktom23ai_medium"
                   number_of_mappers="5"
                   allow_jdbc_theme_based_foi="false"
                   editable="false"
   />
```

## Configure WMTS

```xml
     <public_datasources>
        <public_datasource name="AskTOM_Feb25_DS" include_all_tile_layers="true"/>
     </public_datasources>
```

## Configure Basemap using MapBuilder

getCapabilities URL:
https://ows.terrestris.de/osm/service?REQUEST=GetCapabilities&SERVICE=WMS&VERSION=1.3.0
Layers: OSM-WMS
