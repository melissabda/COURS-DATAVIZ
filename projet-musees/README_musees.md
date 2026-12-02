# Fréquentation des musées de France

## Présentation

Ce projet consiste à réaliser un tableau de bord interactif avec **R Shiny** afin d'explorer l'évolution de la fréquentation des musées en France et de comparer les établissements selon plusieurs critères.

**Question étudiée :** comment la fréquentation des musées a-t-elle évolué et quelles différences observe-t-on entre les établissements ?

L'application permet de suivre les entrées au fil des années, d'identifier les musées les plus fréquentés, de comparer les établissements qui progressent ou reculent et d'étudier les différences entre les régions ainsi que la place des entrées payantes et gratuites.

L'application est accessible en ligne : [ouvrir le tableau de bord](https://lydiaayad.shinyapps.io/musees/).

## Données

La source utilisée est le jeu de données **Fréquentation des musées de France**, publié par le ministère de la Culture.

- [Consulter le jeu de données sur data.gouv.fr](https://www.data.gouv.fr/datasets/frequentation-des-musees-de-france-1)
- Fichier utilisé : `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv`.
- Format : fichier CSV, lu avec un séparateur point-virgule et un encodage UTF-8.

Les années disponibles dans le fichier sont déterminées au chargement des données. La période affichée dans l'application dépend donc du contenu réel du CSV.

## Contenu du tableau de bord

Le tableau de bord est organisé en six parties d'analyse, complétées par un onglet consacré à la conclusion et à la méthode.

1. **Évolution** : une courbe présente le total annuel des entrées des musées suivis. Un second graphique représente les variations d'une année à l'autre. La période de crise sanitaire est signalée lorsqu'elle est incluse dans la sélection.
2. **Qui attire le plus ?** : un classement présente les 15 musées les plus fréquentés durant la dernière année sélectionnée. Un autre graphique compare le poids des petits, moyens et grands musées dans le nombre d'établissements et dans le total des entrées.
3. **Qui progresse ?** : les musées sont répartis entre hausse, baisse et stabilité selon leur variation entre le début et la fin de la période. Les évolutions sont également comparées selon la taille des établissements, et un graphique met en avant les plus fortes hausses et baisses.
4. **Payant ou gratuit ?** : une courbe suit la part des entrées gratuites au fil des années. Un second graphique compare l'évolution des musées selon leur profil de gratuité.
5. **Régions** : les variations de fréquentation sont comparées entre les régions. Le nombre de musées pris en compte est indiqué et un filtre permet de fixer un effectif minimal.
6. **Un musée** : une liste permet de sélectionner un établissement et de consulter son évolution annuelle, avec un signalement des années sans déclaration.

L'onglet **Conclusion et méthode** rassemble une synthèse des résultats, les définitions utilisées, les règles d'intégrité graphique et un bilan de la qualité des données.

Des filtres permettent de sélectionner la période étudiée et une ou plusieurs régions. Certains onglets proposent également des paramètres propres à l'analyse, comme le nombre de musées gagnants et perdants à afficher ou le nombre minimal de musées par région.

## Préparation des données et méthode

Les données sont préparées avant les analyses :

- Les doublons strictement identiques sont supprimés.
- Les conflits restants pour un même couple musée-année sont repérés.
- Lorsqu'un conflit existe, une seule déclaration est conservée : celle présentant le total le plus élevé.
- Les lignes dont le total est nul sont traitées comme des lignes sans fréquentation positive et sont exclues des calculs principaux.
- Les noms des musées et des villes sont harmonisés pour faciliter leur identification.

Pour comparer les années entre elles, l'application retient les musées ayant déclaré des entrées **chaque année de la période sélectionnée**. Cette méthode permet de comparer un ensemble constant d'établissements, plutôt que de confondre l'évolution de la fréquentation avec les changements du nombre de musées déclarants.

Pour les analyses portant sur la dernière année sélectionnée, tous les musées ayant déclaré des entrées cette année-là sont pris en compte.

Les catégories de taille sont définies à partir de la fréquentation moyenne sur la période :
- **Petits** : moins de 10 000 entrées.
- **Moyens** : de 10 000 à 100 000 entrées.
- **Grands** : plus de 100 000 entrées.

Les profils de gratuité sont déterminés à partir de la part des entrées gratuites :
- **Plutôt payants** : moins d'un tiers d'entrées gratuites.
- **Mixtes** : entre un tiers et deux tiers.
- **Plutôt gratuits** : plus de deux tiers.

Les variations entre deux années sont calculées en pourcentage à partir de la valeur initiale et de la valeur finale. Dans l'analyse des musées qui progressent, une variation inférieure ou égale à -20 % est classée en baisse, une variation supérieure ou égale à +20 % en hausse, et les variations intermédiaires sont considérées comme stables.

## Règles d'intégrité graphique retenues

Les choix de visualisation s'appuient sur les règles 17 à 25 du support [GoldenViz – Intégrité](https://goldenviz.org/fr/integrity.html).

| **Règle** | **Application dans le tableau de bord** |
|---|---|
| 17 – Échelle appropriée | Les graphiques en barres utilisent une base à zéro. Les échelles sont adaptées aux quantités ou aux pourcentages représentés. |
| 18 – Type de graphique | Les courbes sont utilisées pour les évolutions temporelles et les barres pour comparer des établissements ou des catégories. |
| 19 – Palette continue | Les couleurs servent principalement à distinguer des catégories et des séries ; aucune palette continue n'est nécessaire dans les graphiques présentés. |
| 20 – Éviter les doubles axes | Les graphiques utilisent un seul axe vertical ; les entrées et les pourcentages ne sont pas superposés sur deux axes. |
| 21 – Base des aires | Aucun graphique en aires n'est utilisé. |
| 22 – Rapport hauteur/largeur | Les dimensions des graphiques sont définies pour conserver une présentation lisible dans les différents onglets. |
| 23 – Classes d'histogramme | Aucun histogramme n'est utilisé dans cette version du tableau de bord. |
| 24 – Couleurs catégorielles | Les couleurs conservent une signification cohérente : bleu pour les entrées payantes, ambre pour les entrées gratuites, turquoise pour les hausses, corail pour les baisses et indigo pour les entrées. |
| 25 – Référence zéro | Une référence à zéro est utilisée dans les graphiques de variation afin de distinguer les hausses des baisses. |

**Le détail des règles et de leur application est présenté dans l'onglet « Conclusion et méthode » de l'application.** Les règles qui ne concernent pas directement un type de graphique utilisé sont signalées comme telles.

## Résultats et interprétation

Les résultats chiffrés dépendent de la période et des régions sélectionnées. Ils ne sont donc pas inscrits à l'avance dans ce README afin de ne pas présenter de valeurs qui ne correspondraient pas à toutes les sélections.

L'application permet notamment d'observer :

- l'évolution du total des entrées des musées suivis ;
- la concentration de la fréquentation parmi les établissements les plus visités ;
- la proportion de musées en hausse, en baisse ou relativement stables ;
- les différences d'évolution selon la taille des établissements ;
- les écarts observés entre les profils de gratuité ;
- les différences de fréquentation entre les régions.

Les comparaisons doivent être interprétées en tenant compte du nombre de musées retenus. Les écarts entre les profils de gratuité constituent des associations observées dans les données et ne démontrent pas que la gratuité est la cause d'une évolution de fréquentation.

## Limites

- Les comparaisons temporelles portent uniquement sur les musées ayant déclaré des entrées chaque année de la période sélectionnée.
- Les résultats ne décrivent donc pas nécessairement l'ensemble des musées français.
- Les déclarations nulles ou absentes ne permettent pas, à elles seules, de conclure à une fermeture.
- Les comparaisons régionales peuvent être moins solides lorsque le nombre de musées suivis est faible.
- Les données disponibles ne permettent pas d'identifier toutes les causes des évolutions observées.

## Installation et lancement

Il faut disposer de **R**. L'utilisation de **RStudio** est recommandée.

Installer les packages nécessaires une seule fois dans la console R :

```r
install.packages(c(
  "shiny",
  "bslib",
  "dplyr",
  "tidyr",
  "ggplot2",
  "scales"
))
```

Placer `app.R` et `ENTREES_ET_CATEGORIES_DE_PUBLIC.csv` dans le même dossier, puis ouvrir ce dossier dans RStudio.

Lancer l'application avec :

```r
shiny::runApp()
```

Si le fichier CSV n'est pas présent dans le dossier attendu, il faut le placer à côté de `app.R` avant de lancer l'application.

## Technologies

- **R** – préparation et analyse des données.
- **Shiny** – développement de l'application interactive.
- **bslib** – mise en forme de l'interface.
- **dplyr** et **tidyr** – manipulation des données.
- **ggplot2** – création des visualisations.
- **scales** – formatage des valeurs et des axes.

## Références

- Ministère de la Culture, [Fréquentation des musées de France – data.gouv.fr](https://www.data.gouv.fr/datasets/frequentation-des-musees-de-france-1).
- [GoldenViz – Règles d'intégrité 17 à 25](https://goldenviz.org/fr/integrity.html).
