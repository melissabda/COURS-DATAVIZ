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

Les graphiques ne répondent pas tous à la même question. Pour interpréter correctement les résultats, il faut regarder à la fois la valeur représentée, la population de musées utilisée et la période sélectionnée.
Évolution de la fréquentation
La courbe annuelle permet de voir si le volume d'entrées des musées suivis augmente ou diminue au cours de la période. Une hausse indique que le total des entrées de ces mêmes établissements est plus élevé ; une baisse indique l'inverse.

Le graphique des variations annuelles complète la courbe : il exprime en pourcentage l'écart entre une année et la précédente. Une valeur positive correspond à une hausse, une valeur négative à une baisse et une valeur proche de zéro à une fréquentation globalement stable. Il faut distinguer une variation en pourcentage d'une variation en nombre d'entrées : une hausse de 10 % ne représente pas le même nombre de visiteurs selon le niveau de départ.

La période 2020-2021 doit être lue avec une attention particulière en raison de la crise sanitaire. Si une forte baisse apparaît à cette période, elle décrit une rupture dans les données de fréquentation, mais le graphique seul ne permet pas de mesurer la part exacte de chaque cause.
Différences entre les musées
Le classement des 15 musées montre quels établissements enregistrent le plus d'entrées pendant la dernière année sélectionnée. Il s'agit d'un classement en volume, et non d'un classement de progression : un musée très fréquenté n'est pas nécessairement celui dont la fréquentation augmente le plus.

Le graphique comparant les tailles met en regard deux proportions. La part des musées indique le poids de chaque catégorie dans le nombre d'établissements ; la part des entrées indique le poids de cette même catégorie dans la fréquentation totale. Si les grands musées représentent une faible part des établissements mais une part importante des entrées, cela signifie que la fréquentation est concentrée dans un nombre relativement limité de grands établissements. À l'inverse, une catégorie dont la part des musées est supérieure à sa part des entrées regroupe beaucoup d'établissements, mais pèse moins dans le total des entrées.

Les seuils de taille sont des catégories descriptives définies dans le projet. Ils ne constituent pas une classification officielle des musées.
Musées en hausse, en baisse ou stables
Le graphique de répartition indique combien de musées ont connu une hausse supérieure ou égale à 20 %, une baisse inférieure ou égale à -20 %, ou une variation comprise entre ces deux seuils entre le début et la fin de la période.

La catégorie « stable » ne signifie donc pas que le nombre d'entrées n'a absolument pas changé : elle regroupe les musées dont la variation reste entre -20 % et +20 %.

Le graphique par taille compare ensuite l'évolution agrégée des entrées des petits, moyens et grands musées. Il faut distinguer cette évolution globale de la proportion de musées individuels en hausse ou en baisse : un groupe peut afficher une hausse totale même si certains de ses établissements perdent des entrées.

Le graphique des gagnants et des perdants présente les écarts en nombre d'entrées entre les deux années retenues. Il met donc en évidence les établissements qui contribuent le plus à la hausse ou à la baisse en volume. Un grand musée peut avoir un écart important en nombre d'entrées même si sa variation en pourcentage est modérée.
Entrées payantes et gratuites
La courbe de la part des entrées gratuites indique quelle proportion des entrées payantes et gratuites déclarées correspond à des entrées gratuites. Une hausse de cette part signifie que les entrées gratuites représentent une fraction plus importante de la somme des entrées payantes et gratuites renseignées. Elle ne signifie pas nécessairement que le nombre total d'entrées gratuites a augmenté : la part peut aussi évoluer si les entrées payantes diminuent.

Le graphique par profil compare l'évolution de fréquentation des musées classés selon leur part d'entrées gratuites sur la période. Il permet de constater si les groupes ont connu des trajectoires différentes. Cette comparaison est descriptive : elle ne démontre pas que la gratuité provoque une hausse ou une baisse de fréquentation. D'autres caractéristiques, comme la taille ou la localisation des musées, peuvent également différer entre les groupes.
Comparaison entre les régions
Le graphique régional compare la variation du total des entrées des musées suivis dans chaque région entre la première et la dernière année de la période. Une valeur positive correspond à une progression du total régional ; une valeur négative correspond à un recul.

Le nombre de musées indiqué à côté de chaque région est essentiel pour interpréter le résultat. Une variation calculée sur un petit nombre d'établissements peut être fortement influencée par la situation d'un seul musée. Le filtre d'effectif minimal permet d'écarter les régions qui reposent sur trop peu de musées pour la comparaison souhaitée.

Une région qui progresse le plus n'est pas nécessairement celle qui accueille le plus de visiteurs : le graphique compare des taux d'évolution, pas les volumes absolus de fréquentation.
Évolution d'un musée
La fiche individuelle permet de suivre le nombre d'entrées déclaré par un établissement au fil des années. Elle aide à repérer une tendance, une hausse, une baisse ou une rupture dans sa série.

Les années signalées comme sans déclaration ne doivent pas être interprétées comme des années à zéro entrée. Elles indiquent qu'aucune donnée exploitable n'est disponible pour cet établissement dans le fichier.
Précautions d'interprétation et limites
- Les comparaisons temporelles reposent sur les musées ayant déclaré des entrées chaque année de la période sélectionnée. Les résultats ne décrivent donc pas nécessairement l'ensemble des musées français.
- Les résultats changent selon la période et les régions sélectionnées.
- Les données décrivent des évolutions et des différences, mais ne permettent pas à elles seules d'en établir les causes.
- Les comparaisons régionales peuvent être sensibles au nombre de musées suivis et à la situation de quelques grands établissements.
- Les profils de gratuité sont construits à partir des entrées payantes et gratuites renseignées ; ils ne démontrent pas un effet causal de la politique tarifaire.
- Les lignes dont le total est nul sont exclues des calculs principaux. Leur présence ne permet pas, à elle seule, de conclure à une fermeture ou à une absence de déclaration.
- En cas de conflit pour un même musée et une même année, la conservation de la valeur totale la plus élevée est une règle de traitement appliquée au projet ; elle ne garantit pas que cette déclaration soit nécessairement la plus exacte.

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
