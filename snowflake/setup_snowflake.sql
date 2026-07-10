CREATE WAREHOUSE etl_wh
  WAREHOUSE_SIZE = 'XSMALL'
  auto_suspend = 60
  auto_resume = TRUE;


-- ============ BASE & SCHÉMAS ============
CREATE DATABASE IF NOT EXISTS retail_db;

CREATE SCHEMA IF NOT EXISTS retail_db.raw;      -- données brutes ingérées depuis S3
CREATE SCHEMA IF NOT EXISTS retail_db.staging;  -- nettoyage dbt
CREATE SCHEMA IF NOT EXISTS retail_db.marts;    -- modèle décisionnel final

-- ============ RÔLES (moindre privilège) ============
CREATE ROLE IF NOT EXISTS loader;       -- charge les données dans RAW
CREATE ROLE IF NOT EXISTS transformer;  -- exécute dbt (staging + marts)
CREATE ROLE IF NOT EXISTS reader;       -- lecture seule des marts

-- ============ GRANTS SUR LE WAREHOUSE ============
GRANT USAGE ON WAREHOUSE etl_wh TO ROLE loader;
GRANT USAGE ON WAREHOUSE etl_wh TO ROLE transformer;
GRANT USAGE ON WAREHOUSE etl_wh TO ROLE reader;

-- ============ GRANTS SUR LA BASE ============
GRANT USAGE ON DATABASE retail_db TO ROLE loader;
GRANT USAGE ON DATABASE retail_db TO ROLE transformer;
GRANT USAGE ON DATABASE retail_db TO ROLE reader;

-- ============ GRANTS PAR SCHÉMA ============
-- loader : écrit dans RAW
GRANT USAGE, CREATE TABLE ON SCHEMA retail_db.raw TO ROLE loader;

-- transformer : lit RAW, écrit dans STAGING et MARTS
GRANT USAGE ON SCHEMA retail_db.raw TO ROLE transformer;
GRANT SELECT ON ALL TABLES IN SCHEMA retail_db.raw TO ROLE transformer;
GRANT SELECT ON FUTURE TABLES IN SCHEMA retail_db.raw TO ROLE transformer;
GRANT USAGE, CREATE TABLE, CREATE VIEW ON SCHEMA retail_db.staging TO ROLE transformer;
GRANT USAGE, CREATE TABLE, CREATE VIEW ON SCHEMA retail_db.marts TO ROLE transformer;

-- reader : lit seulement MARTS
GRANT USAGE ON SCHEMA retail_db.marts TO ROLE reader;
GRANT SELECT ON ALL TABLES IN SCHEMA retail_db.marts TO ROLE reader;
GRANT SELECT ON FUTURE TABLES IN SCHEMA retail_db.marts TO ROLE reader;

-- ============ RATTACHER LES RÔLES À TON UTILISATEUR ============
GRANT ROLE loader TO USER TOURESOUMAILOU19;
GRANT ROLE transformer TO USER TOURESOUMAILOU19;
GRANT ROLE reader TO USER TOURESOUMAILOU19;