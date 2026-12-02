# Fréquentation des musées de France

**Auteur :** À compléter  
**Application en ligne :** À compléter après le déploiement

Tableau de bord interactif réalisé avec **R Shiny** dans le cadre de l'exercice consacré à l'intégrité des visualisations.

## 1. Présentation du projet

**Question d'analyse**

> Comment la fréquentation des musées a-t-elle évolué et quelles différences observe-t-on entre les établissements ?

**Source des données**

- Ministère de la Culture, [Fréquentation des musées de France](https://www.data.gouv.fr/datasets/frequentation-des-musees-de-france-1).
- Fichier utilisé : `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv`.
- Période étudiée : 2014 à 2024.

L'application permet d'explorer les données selon la période, la région et le musée sélectionné.

## 2. Installation et lancement

Prérequis : R installé, RStudio recommandé, et le fichier CSV placé dans le même dossier que `app.R`.

Installer les packages une seule fois :

```r
install.packages(c("shiny", "bslib", "dplyr", "tidyr", "ggplot2", "scales"))
```

Ouvrir `app.R` dans RStudio puis cliquer sur **Run App**. Il est également possible de lancer l'application depuis la console, en se plaçant dans le dossier du projet :

```r
shiny::runApp()
```

Le fichier `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv` doit rester accessible à côté de `app.R`.

## 3. Fonctionnement du tableau de bord

Les filtres de période et de région actualisent les résultats. Les onglets suivent la question d'analyse.

| Partie | Objectif | Visualisations et informations |
|---|---|---|
| Évolution | Observer la fréquentation au fil du temps | Évolution annuelle des entrées et variation d'une année à l'autre |
| Musées les plus fréquentés | Comparer les établissements | Classement des 15 musées les plus visités et répartition par taille |
| Progression des musées | Repérer les évolutions différentes | Musées en hausse ou en baisse, évolution selon la taille, principaux gagnants et perdants |
| Entrées payantes et gratuites | Comparer les catégories d'entrées | Part des entrées gratuites et comparaison selon le profil de gratuité |
| Régions | Comparer les évolutions territoriales | Évolution par région, avec le nombre de musées concernés |
| Un musée | Étudier un établissement particulier | Évolution annuelle du musée sélectionné |
| Conclusion et méthode | Expliquer les résultats et les choix méthodologiques | Synthèse, définitions et limites des données |

## 4. Préparation et précautions concernant les données

Le nombre de musées présents dans les données varie selon les années. Comparer directement les totaux annuels peut donc mélanger l'évolution de la fréquentation et l'évolution du nombre d'établissements ayant renseigné leurs données.

Pour limiter ce biais, les comparaisons d'évolution sur l'ensemble de la période sont réalisées sur un groupe constant de musées ayant renseigné leurs données chaque année de 2014 à 2024. Selon l'analyse du projet, ce groupe comprend 547 musées.

Les lignes dont le nombre d'entrées est égal à zéro sont traitées comme des données non déclarées et ne sont pas utilisées dans les calculs de fréquentation. Il s'agit d'une convention de traitement : cela ne permet pas d'affirmer que le musée était fermé.

## 5. Principaux résultats

Les chiffres ci-dessous sont ceux consignés dans l'analyse fournie pour le projet. Ils doivent être interprétés en tenant compte des choix de traitement décrits plus haut.

- **Évolution générale :** parmi les 547 musées suivis chaque année, les entrées passent de 53,1 millions en 2014 à 59,3 millions en 2024, soit une hausse de 11,7 %. La fréquentation diminue fortement en 2020, puis remonte à partir de 2021.
- **Différences entre établissements :** en 2024, les 110 grands musées identifiés dans l'analyse représentent 77 % des entrées.
- **Une évolution inégale :** 47 % des musées suivis enregistrent moins d'entrées en 2024 qu'en 2014.
- **Entrées gratuites :** la part des entrées gratuites varie selon les années. Les musées classés comme plutôt gratuits affichent une progression supérieure à celle des musées classés comme plutôt payants dans l'analyse.
- **Différences régionales :** les évolutions ne sont pas identiques d'une région à l'autre. Certaines variations peuvent être fortement influencées par un seul établissement.

## 6. Interprétation

La fréquentation des musées suivis dépasse en 2024 son niveau de 2014, malgré une forte baisse en 2020. Cette évolution générale masque cependant des situations différentes selon les établissements.

Les grands musées concentrent une part importante des entrées, tandis que de nombreux petits établissements connaissent une évolution plus modérée. Il est donc nécessaire de ne pas se limiter au total national.

Les différences observées entre les musées plutôt gratuits et les musées plutôt payants constituent une association dans les données. Elles ne démontrent pas que la gratuité est à elle seule responsable de l'évolution de la fréquentation. D'autres caractéristiques, comme la taille ou la localisation, peuvent également intervenir.

## 7. Règles d'intégrité des visualisations appliquées

Le tableau de bord prend en compte les règles 17 à 25 du support [GoldenViz – Intégrité](https://goldenviz.org/fr/integrity.html).

| Règle | Application dans le projet |
|---|---|
| 17 – Échelle appropriée | Les échelles sont choisies pour représenter les amplitudes sans exagérer les écarts. Les graphiques en barres commencent à zéro. |
| 18 – Type de graphique | Les courbes représentent les évolutions temporelles. Les barres servent à comparer des musées, des régions ou des catégories. |
| 19 – Qualité de la palette continue | Aucune palette continue n'est nécessaire dans les graphiques actuels. |
| 20 – Éviter les doubles axes | Un seul axe vertical est utilisé par graphique. |
| 21 – Base des aires | Aucun graphique en aires n'est utilisé. |
| 22 – Rapport hauteur/largeur cohérent | Les dimensions des graphiques comparables sont conservées de manière cohérente. |
| 23 – Qualité des classes d'histogramme | Aucun histogramme n'est utilisé. Les catégories de taille ou d'évolution reposent sur des seuils explicites. |
| 24 – Cohérence des couleurs catégorielles | Une couleur conserve la même signification d'un graphique à l'autre et la légende précise les catégories. |
| 25 – Référence zéro pour les valeurs divergentes | Une ligne de référence à zéro est affichée sur les graphiques de variation. |

L'étude détaillée de chaque règle est présentée dans `PARTIE1_regles_17_a_25.md`.

## 8. Limites de l'analyse

- Le nombre de musées renseignant leurs données varie selon les années.
- Les lignes à zéro sont considérées comme non déclarées pour les besoins de l'analyse ; cette interprétation reste une convention.
- Les comparaisons sur toute la période reposent sur les musées présents chaque année, ce qui réduit le nombre d'établissements étudiés.
- Les résultats régionaux peuvent être sensibles à la présence d'un établissement très fréquenté.
- Le jeu de données ne permet pas, à lui seul, d'expliquer les causes des évolutions observées.

## 9. Déploiement en ligne (bonus)

Le déploiement peut être réalisé avec [shinyapps.io](https://www.shinyapps.io/). Après avoir créé un compte et configuré `rsconnect` avec les identifiants fournis par shinyapps.io, lancer :

```r
install.packages("rsconnect")
rsconnect::deployApp()
```

Ne jamais publier le token ou le secret shinyapps.io dans le dépôt GitHub. Ces identifiants doivent rester confidentiels.

Une fois le déploiement terminé, ajouter l'adresse publique de l'application en haut de ce README.

## 10. Structure du dépôt

```text
projet-musees/
├── app.R
├── ENTREES_ET_CATEGORIES_DE_PUBLIC.csv
├── PARTIE1_regles_17_a_25.md
└── README.md
```

`app.R` contient le code de l'application, le CSV contient les données utilisées, `PARTIE1_regles_17_a_25.md` présente l'étude des règles 17 à 25 et `README.md` documente le projet et son utilisation.
