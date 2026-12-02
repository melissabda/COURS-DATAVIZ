# Fréquentation des musées de France

## Présentation

Ce projet consiste à réaliser un tableau de bord interactif avec **R Shiny** afin d'explorer la fréquentation des musées en France entre 2014 et 2024.

La question étudiée est la suivante

> Comment la fréquentation des musées a-t-elle évolué et quelles différences observe-t-on entre les établissements ?

Le tableau de bord permet de consulter les évolutions annuelles, de comparer les établissements et les régions, et d'examiner les catégories d'entrées déclarées.

## Source des données

Les données proviennent du jeu de données **Fréquentation des musées de France**, publié par le Ministère de la Culture sur data.gouv.fr.

- [Consulter le jeu de données sur data.gouv.fr](https://www.data.gouv.fr/datasets/frequentation-des-musees-de-france-1)
- Fichier utilisé : `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv`
- Période présente dans le fichier : 2014 à 2024

Le fichier CSV est lu avec le séparateur point-virgule et un encodage UTF-8.

## Contenu du tableau de bord

L'application comporte cinq onglets.

### 1. Vue d'ensemble

Cette partie présente des indicateurs calculés à partir de la sélection en cours

- le cumul des entrées sur les lignes retenues ;
- le nombre de musées observés ;
- la médiane des entrées par ligne musée-année ;
- le nombre d'années sélectionnées.

Deux graphiques complètent cette vue

- une courbe de l'évolution annuelle du total des entrées ;
- un graphique en barres du nombre de musées renseignés par année.

Une phrase de synthèse indique également la variation du total entre la première et la dernière année de la sélection.

### 2. Établissements

Cette partie permet d'étudier les différences de fréquentation entre les musées.

Elle contient

- un histogramme de la distribution des entrées par ligne musée-année, avec une échelle logarithmique sur l'axe horizontal ;
- un classement des 15 musées ayant le plus d'entrées cumulées sur la période sélectionnée ;
- un outil de comparaison entre deux années, fondé sur les musées présents dans les deux années.

Pour la comparaison entre deux années, le graphique représente la distribution des variations en pourcentage. Une ligne verticale à zéro distingue les évolutions positives et négatives.

### 3. Territoires

Cette partie compare les régions à partir de deux indicateurs

- le total des entrées cumulées par région ;
- la médiane des entrées par ligne musée-année dans chaque région.

Le total régional dépend notamment du nombre de musées renseignés. La médiane apporte un autre point de vue, moins sensible aux valeurs très élevées de certains établissements.

### 4. Catégories de publics

Deux graphiques sont proposés

- l'évolution annuelle des entrées déclarées comme payantes et gratuites ;
- la comparaison des sommes renseignées pour les différentes catégories de publics disponibles dans le fichier.

Les catégories de publics ne sont pas nécessairement exhaustives ni mutuellement exclusives. Les valeurs manquantes varient selon les catégories. Leurs sommes ne doivent donc pas être interprétées comme une répartition complète de l'ensemble des visiteurs.

### 5. Qualité des données

Cet onglet présente un bilan du fichier, les couples musée-année présentant plusieurs lignes après retrait des copies strictement identiques, ainsi qu'un rappel des règles d'intégrité graphique prises en compte.

Le bilan indique notamment le nombre de lignes, les années observées, les doublons retirés, les couples musée-année ambigus exclus des analyses, les valeurs nulles ou manquantes et les écarts entre le total déclaré et la somme des entrées payantes et gratuites.

## Filtres et interactions

Le panneau latéral permet de

- sélectionner une période d'étude ;
- sélectionner une ou plusieurs régions ;
- importer un fichier CSV si celui-ci n'est pas placé à côté de `app.R` ;
- choisir d'exclure ou non les musées dont la variable `ferme` vaut `OUI`.

Les graphiques et indicateurs sont actualisés en fonction de la sélection.

## Préparation des données

Le traitement est réalisé dans le code de l'application avant le calcul des indicateurs.

1. Le fichier CSV est importé avec le séparateur `;`.
2. Les colonnes utilisées pour les calculs sont converties en valeurs numériques lorsque cela est nécessaire.
3. Les copies de lignes strictement identiques sont retirées.
4. Les couples `IDPatrimostat` et `annee` qui possèdent encore plusieurs lignes sont repérés.
5. Ces couples ambigus sont exclus des calculs principaux, car il n'est pas possible de déterminer automatiquement quelle ligne doit être retenue.
6. Les valeurs manquantes ne sont pas remplacées automatiquement par zéro.
7. Les lignes dont le total est égal à zéro sont conservées. Elles ne sont pas assimilées automatiquement à une fermeture.

Le nombre de doublons et de couples ambigus est consultable dans l'onglet « Qualité des données ».

## Règles d'intégrité graphique

Les choix de visualisation s'appuient sur les règles 17 à 25 du support [GoldenViz – Intégrité](https://goldenviz.org/fr/integrity.html).

| Règle | Choix réalisé dans l'application |
|---|---|
| 17 – Échelle appropriée | Les graphiques en barres utilisent une base à zéro. L'histogramme de fréquentation utilise une échelle logarithmique sur l'axe horizontal afin de rendre lisible une distribution très étendue. |
| 18 – Type de graphique | Les courbes représentent les évolutions dans le temps. Les barres comparent des catégories. Les histogrammes représentent des distributions. |
| 19 – Palette continue | Les graphiques actuels ne reposent pas sur une palette continue de valeurs. Les couleurs utilisées servent principalement à distinguer les séries payantes et gratuites. |
| 20 – Doubles axes | Aucun graphique ne superpose deux axes verticaux. Les séries payantes et gratuites sont représentées sur le même axe et dans la même unité. |
| 21 – Base des aires | Aucun graphique en aires n'est utilisé. Les évolutions temporelles sont représentées par des courbes. |
| 22 – Rapport hauteur/largeur | Des hauteurs de graphiques sont définies dans l'interface afin de garder une présentation lisible et cohérente entre les parties. |
| 23 – Classes d'histogramme | Les histogrammes utilisent un nombre de classes fixé à 35 dans le code. Ce choix est identique pour la distribution des entrées et celle des variations. |
| 24 – Couleurs catégorielles | Les entrées payantes sont représentées en bleu et les entrées gratuites en ambre. Les couleurs restent identiques dans le graphique concerné. |
| 25 – Référence zéro | Le graphique de comparaison entre deux années affiche une ligne verticale à zéro pour distinguer les variations positives et négatives. |

Ces choix sont appliqués aux visualisations présentes dans cette version de l'application. Les règles qui ne concernent pas directement un graphique utilisé sont signalées comme telles.

## Résultats et interprétation

Le tableau de bord permet de mettre en évidence plusieurs aspects de la fréquentation des musées

- La courbe annuelle permet de repérer les périodes de hausse et de baisse du total des entrées déclarées.
- Le nombre de musées renseignés par année aide à interpréter les variations du total. Une variation du total peut être liée à la fréquentation des établissements, mais aussi au nombre de musées présents dans les données.
- Le classement montre que les établissements n'accueillent pas tous le même nombre de visiteurs.
- La distribution et la médiane complètent le total, car quelques musées très fréquentés peuvent peser fortement dans les résultats.
- Les comparaisons entre deux années permettent de distinguer les musées dont la fréquentation augmente de ceux dont elle diminue, parmi les établissements présents dans les deux années retenues.
- Les comparaisons régionales doivent être lues en tenant compte du nombre de musées renseignés dans chaque région.
- Les entrées payantes et gratuites sont comparées séparément. Les catégories de publics sont interprétées avec prudence en raison des valeurs manquantes et de leur possible chevauchement.

Les résultats affichés dépendent des filtres choisis par l'utilisateur. Il n'existe donc pas un seul résultat valable pour toutes les sélections.

## Limites de l'analyse

- Le nombre de musées renseignés varie selon les années.
- Les totaux annuels et régionaux peuvent être influencés par le nombre d'établissements présents dans la sélection.
- Les couples musée-année présentant plusieurs lignes après retrait des copies identiques sont exclus des calculs principaux.
- Les lignes avec un total égal à zéro sont conservées. Leur présence ne permet pas, à elle seule, de conclure à une fermeture ou à une absence de déclaration.
- Les catégories de publics peuvent comporter des valeurs manquantes et ne sont pas nécessairement exhaustives ou exclusives.
- Le total des entrées payantes et gratuites peut différer du total déclaré. L'application signale ces écarts dans le bilan qualité.
- Les données décrivent des évolutions et des différences, mais ne permettent pas à elles seules d'en établir les causes.

## Installation

Il faut disposer de **R**. L'utilisation de **RStudio** est recommandée.

Les packages nécessaires sont

- `shiny`
- `dplyr`
- `tidyr`
- `ggplot2`
- `readr`
- `scales`

Pour les installer, exécuter une seule fois cette commande dans la console R

```r
install.packages(c(
  "shiny",
  "dplyr",
  "tidyr",
  "ggplot2",
  "readr",
  "scales"
))
```

## Lancer l'application

1. Télécharger ou cloner le dépôt GitHub.
2. Ouvrir le dossier du projet dans RStudio.
3. Vérifier que `app.R` et `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv` se trouvent dans le même dossier.
4. Ouvrir le fichier `app.R`.
5. Cliquer sur **Run App** dans RStudio.

Il est également possible de lancer l'application depuis la console R, après s'être placé dans le dossier contenant les fichiers

```r
shiny::runApp()
```

Si le CSV n'est pas dans le même dossier que `app.R`, l'application affiche un bouton permettant de l'importer manuellement.

## Structure du projet

```text
projet-musees/
├── app.R
├── ENTREES_ET_CATEGORIES_DE_PUBLIC.csv
├── README.md
└── analyse/
    └── PARTIE1_regles_17_a_25.md
```

## Déploiement en ligne (facultatif)

Le déploiement peut être réalisé avec [shinyapps.io](https://www.shinyapps.io/).

Le package `rsconnect` est nécessaire pour publier l'application. Son installation et la configuration du compte sont indépendantes du lancement local du tableau de bord.

Ne pas publier le token ou le secret du compte shinyapps.io sur GitHub. Ces informations doivent rester privées.

## Références

- Ministère de la Culture, [Fréquentation des musées de France – data.gouv.fr](https://www.data.gouv.fr/datasets/frequentation-des-musees-de-france-1).
- [GoldenViz – Intégrité des visualisations](https://goldenviz.org/fr/integrity.html).
