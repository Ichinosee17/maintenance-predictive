# maintenance-predictive
Analyse et modèle d'alerte de pannes sur 10 000 équipements : Python, SQL (BigQuery), Power BI.
# Maintenance prédictive d'un parc d'équipements

Projet d'analyse de données : identifier les équipements à risque de panne et chiffrer l'intérêt d'une maintenance préventive.


> **Données synthétiques.** J'utilise le dataset public AI4I 2020 (UCI / Kaggle) comme substitut : il simule des capteurs d'équipements industriels. Les coûts utilisés dans le dashboard sont fictifs et modifiables.

---

## Contexte et questions métier

Le parc suivi compte **10 000 équipements** (types L, M, H), dont **339 pannes (3,39 %)**. Une panne imprévue immobilise un équipement ; une inspection préventive coûte moins cher mais mobilise des techniciens.

Questions traitées :

1. Quel est le taux de panne, et selon quel type d'équipement ?
2. Quels paramètres de fonctionnement sont associés aux pannes (usure, couple, vitesse, températures) ?
3. Peut-on repérer à l'avance les équipements à risque pour planifier la maintenance ?
4. Quel gain financier ce repérage peut-il apporter, selon les coûts retenus ?

## Outils

| Étape | Outil |
|---|---|
| Exploration, nettoyage, modèle | Python (pandas, scikit-learn) |
| Analyse des facteurs de risque | SQL (BigQuery) |
| Restitution | Power BI (3 pages) |

## Principaux résultats

**1. Un risque qui se concentre sur deux situations**

- **Type d'équipement** : le taux de panne est de **3,92 %** pour le type L (235 pannes sur 6 000), 2,77 % pour M (83 sur 2 997) et 2,09 % pour H (21 sur 1 003). Le type L concentre 69 % des pannes pour 60 % du parc : l'écart existe, mais il est bien plus modeste que ne le suggère le nombre brut de pannes.
- **Usure de l'outil** : le taux de panne reste stable (2,2 % à 2,7 %) jusqu'à 199 minutes, puis monte à **15,4 %** à partir de 200 minutes. Ces 801 équipements (8 % du parc) concentrent 123 pannes, soit **36 %** du total.
- **Couple** : au-dessus de 50 Nm, le taux atteint **13,4 %**. Ces 1 573 équipements (16 % du parc) représentent 211 pannes, soit **62 %** du total. Un léger regain apparaît aussi sous 30 Nm (2,7 %, contre 0,6 % entre 30 et 39 Nm).
- **Cumul des deux** : quand l'usure (200 min et plus) et le couple (50 Nm et plus) sont tous deux élevés, **54,5 % des équipements tombent en panne** (66 sur 121), contre 3,4 % en moyenne.

**2. Des modes de panne inégalement répartis**

Les pannes de surcharge (OSF) touchent presque uniquement le type L (87 cas sur 98). Une panne pouvant cumuler plusieurs modes, le total des modes (373) dépasse le nombre de pannes (339).

**3. Un modèle d'alerte utile, évalué sans biais**

Un modèle random forest attribue à chaque équipement un score de risque. Évalué sur un jeu de test de 2 000 équipements (68 pannes), avec un seuil d'alerte de 0,75 :

| Indicateur | Résultat |
|---|---|
| Pannes détectées | 55 sur 68 (**recall 81 %**) |
| Alertes justifiées | 55 sur 59 (**precision 93 %**) |
| Fausses alertes | 4 |
|![Maintenance prédictive](maintenance-prédictive/dashboard/captures/Page3.png)
|![Facteur de risque](maintenance-prédictive/dashboard/captures/Page2.png)
|![Rapport maintenance](maintenance-prédictive/dashboard/captures/Page1.png) 

Avec des coûts fictifs de 5 000 € par panne imprévue et 500 € par inspection, la maintenance prédictive ramène le coût de 340 K€ à 94,5 K€ sur cet échantillon (économie estimée : 245,5 K€).

## Recommandations

- Planifier en priorité l'inspection des équipements qui approchent de **200 minutes d'usure** : c'est là que le risque change d'ordre de grandeur.
- Surveiller les équipements soumis à un **couple supérieur à 50 Nm**, surtout s'ils sont déjà usés.
- Fixer le seuil d'alerte selon le coût relatif d'une panne et d'une inspection : le dashboard permet de tester plusieurs hypothèses.

## Méthode

1. **Exploration (Python)** : contrôle de la qualité des données, analyse du déséquilibre (3,4 % de pannes), renommage des colonnes.
2. **Analyse SQL (BigQuery)** : taux de panne par type, par tranche d'usure, par tranche de couple, répartition des modes de panne.
3. **Modèle** : random forest avec pondération des classes. Les cinq indicateurs de mode de panne (TWF, HDF, PWF, OSF, RNF) sont **exclus** des variables explicatives, car ils ne sont connus qu'après la panne (fuite de données).
4. **Variables dérivées** : écart de température, puissance mécanique (couple × vitesse), croisement usure × couple. En validation croisée à 5 plis, elles font passer l'AP moyenne de **0,73 à 0,88**.
5. **Choix des métriques** : un modèle prédisant toujours « pas de panne » aurait 96,6 % d'accuracy sur le jeu de test. J'évalue donc le recall, la precision et l'AP (average precision).
6. **Seuil d'alerte** : 0,75, choisi pour détecter au moins 80 % des pannes. Une panne imprévue coûtant plus cher qu'une inspection, on accepte quelques fausses alertes.
7. **Dashboard Power BI** : page 1 « Rapport maintenance », page 2 « Facteur de risque », page 3 « Maintenance prédictive » (seuil et coûts modifiables, calculs sur le jeu de test).

## Limites

- Données **synthétiques** : les variables dérivées reflètent les règles de génération du dataset. Sur des données réelles de flotte, le gain serait probablement plus modeste.
- Le seuil de 0,75 a été choisi sur le jeu de test : les performances annoncées sont légèrement optimistes.
- Pas de dimension temporelle : le modèle ne suit pas l'évolution d'un équipement dans le temps.
- Les coûts de panne et d'inspection sont des hypothèses, pas des données réelles.
- Les pages 1 et 2 du dashboard portent sur les 10 000 équipements (description) ; la page 3 porte uniquement sur le jeu de test.

## Structure du dépôt

```
├── README.md
├── data/
│   ├── maintenance.csv            # dataset AI4I 2020 nettoyé
│   └── maintenance_scores.csv     # scores de risque exportés pour Power BI
├── notebooks/
│   ├── EDA.ipynb                  # exploration, export
│   └── modele_maintenance.ipynb   # modèle, seuil, export
├── sql/
│   └── analyse_bigquery.sql       # requêtes d'analyse
├── dashboard/
│   ├── maintenance.pbix
│   └── captures/                  # une image par page
        ├── Page1.png
        ├── Page2.png
        └── Page3.png
```

## Source des données

AI4I 2020 Predictive Maintenance Dataset (UCI Machine Learning Repository, également disponible sur Kaggle).
