-- =====================================================================
-- Olist Lakehouse: Unity Catalog setup (Azure Databricks)
-- Run once in the Databricks SQL Editor (Serverless Starter Warehouse).
--
-- Prerequisites (done in the UI, not in SQL):
--   1. Azure: storage account `stolistlakeed` (ADLS Gen2, hierarchical
--      namespace on) with containers: landing, bronze, silver, gold
--   2. Azure: access connector `unity-catalog-access-connector` given the
--      "Storage Blob Data Contributor" role on the storage account
--   3. Databricks: storage credential `cred_olist_lake`
--      (Catalog > External data > Credentials > Azure Managed Identity,
--       using the access connector's Resource ID)
--   4. Databricks: external location `loc_landing` created in the UI
--      (Force create; optional file events test failed)
-- =====================================================================

-- 1. External locations: one per container
CREATE EXTERNAL LOCATION IF NOT EXISTS loc_landing
  URL 'abfss://landing@stolistlakeed.dfs.core.windows.net/'
  WITH (STORAGE CREDENTIAL cred_olist_lake);

CREATE EXTERNAL LOCATION IF NOT EXISTS loc_bronze
  URL 'abfss://bronze@stolistlakeed.dfs.core.windows.net/'
  WITH (STORAGE CREDENTIAL cred_olist_lake);

CREATE EXTERNAL LOCATION IF NOT EXISTS loc_silver
  URL 'abfss://silver@stolistlakeed.dfs.core.windows.net/'
  WITH (STORAGE CREDENTIAL cred_olist_lake);

CREATE EXTERNAL LOCATION IF NOT EXISTS loc_gold
  URL 'abfss://gold@stolistlakeed.dfs.core.windows.net/'
  WITH (STORAGE CREDENTIAL cred_olist_lake);

-- 2. Schemas: one per medallion layer, each stored in its own container
CREATE SCHEMA IF NOT EXISTS dbw_olist.bronze
  MANAGED LOCATION 'abfss://bronze@stolistlakeed.dfs.core.windows.net/';

CREATE SCHEMA IF NOT EXISTS dbw_olist.silver
  MANAGED LOCATION 'abfss://silver@stolistlakeed.dfs.core.windows.net/';

CREATE SCHEMA IF NOT EXISTS dbw_olist.gold
  MANAGED LOCATION 'abfss://gold@stolistlakeed.dfs.core.windows.net/';

-- 3. Quick checks
SHOW EXTERNAL LOCATIONS;
SHOW SCHEMAS IN dbw_olist;