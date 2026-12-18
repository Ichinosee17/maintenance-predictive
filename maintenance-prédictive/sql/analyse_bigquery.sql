-- ============================================================
-- analyse_bigquery.sql
-- Projet : Maintenance Prédictive
-- Description : Regroupe toutes les requêtes d'analyse
-- Auteur : Herman Kiyindou
-- ===================================================------------------------------------------------------------
-- 1.  TAUX DE PANNE PAR TYPE D'EQUIPEMENT
-- ------------------------------------------------------------

SELECT  
  type,
  COUNT(*) AS nb_machines,
  SUM(machine_failure) AS nb_pannes,
  ROUND(SAFE_DIVIDE(SUM(machine_failure), COUNT(*)) * 100, 2) AS taux_panne_pct
FROM mon_projet
GROUP BY type
ORDER BY taux_panne_pct DESC;

------------------------------------------------------------
-- 2. PANNES PAR TYPE DE DÉFAILLANCE (twf, hdf, osf, rnf, pwf)
-- ------------------------------------------------------------

SELECT
  type,
  SUM(TWF) AS usure_outil,
  SUM(HDF) AS dissipation_chaleur,
  SUM(PWF) AS puissance,
  SUM(OSF) AS surcharge,
  SUM(RNF) AS aleatoire
FROM mon_projet
GROUP BY type
ORDER BY type;

-- ------------------------------------------------------------
-- 3. TAUX DE PANNE PAR NIVEAU DE COUPLE
-- ------------------------------------------------------------

SELECT
  CASE
    WHEN torque_nm < 30 THEN '1. < 30 Nm'
    WHEN torque_nm < 40 THEN '2. 30-39 Nm'
    WHEN torque_nm < 50 THEN '3. 40-49 Nm'
    ELSE '4. 50+ Nm'
  END AS tranche_couple,
  COUNT(*) AS nb_machines,
  SUM(machine_failure) AS nb_pannes,
  ROUND(SAFE_DIVIDE(SUM(machine_failure), COUNT(*)) * 100, 2) AS taux_panne_pct
FROM mon_projet
GROUP BY tranche_couple
ORDER BY tranche_couple;

-- ------------------------------------------------------------
-- 4. TAUX DE PANNE PAR NIVEAU D'USURE
-- ------------------------------------------------------------

SELECT
  CASE
    WHEN tool_wear_min < 50  THEN '1. 0-49'
    WHEN tool_wear_min < 100 THEN '2. 50-99'
    WHEN tool_wear_min < 150 THEN '3. 100-149'
    WHEN tool_wear_min < 200 THEN '4. 150-199'
    ELSE '5. 200+'
  END AS tranche_usure,
  COUNT(*) AS nb_machines,
  SUM(machine_failure) AS nb_pannes,
  ROUND(SAFE_DIVIDE(SUM(machine_failure), COUNT(*)) * 100, 2) AS taux_panne_pct
FROM mon_projet
GROUP BY tranche_usure
ORDER BY tranche_usure;

-- ------------------------------------------------------------
-- 5. TAUX DE PANNE SELON USURE × COUPLE (matrice croisée)
-- ------------------------------------------------------------

WITH base AS (
  SELECT
    machine_failure,
    IF(tool_wear_min >= 200, 'usure élevée', 'usure normale') AS usure,
    IF(torque_nm >= 50, 'couple élevé', 'couple normal') AS couple
  FROM mon_projet
)
SELECT
  usure,
  couple,
  COUNT(*) AS nb_machines,
  SUM(machine_failure) AS nb_pannes,
  ROUND(SAFE_DIVIDE(SUM(machine_failure), COUNT(*)) * 100, 2) AS taux_panne_pct
FROM base
GROUP BY usure, couple
HAVING COUNT(*) >= 30
ORDER BY taux_panne_pct DESC;
