# Une même donnée, plusieurs interprétations : les émissions de CO₂ par pays

## Problématique

Quels pays contribuent le plus aux émissions de CO₂, et comment notre interprétation change-t-elle selon les indicateurs et les représentations graphiques utilisés ?

## Données

Les données viennent de [Our World in Data](https://github.com/owid/co2-data). Elles reprennent les chiffres du Global Carbon Project.

- Le fichier contient 56 269 lignes et 79 colonnes, de 1750 à 2025.
- J'ai gardé uniquement les pays et retiré les regroupements (Monde, Europe, pays à revenu élevé…) grâce à la colonne `iso_code`.
- J'ai pris 2024 comme année de référence : c'est la dernière année pour laquelle on a aussi les émissions de consommation (il n'y en a aucune en 2025).
- Les colonnes utilisées sont `country`, `year`, `population`, `co2` (millions de tonnes), `co2_per_capita` (tonnes par habitant) et `consumption_co2_per_capita`.
- Pour le classement par habitant, j'ai retiré les pays de moins d'un million d'habitants (159 pays restent).
- Le code est dans [`analyse_co2.py`](analyse_co2.py) (Python, pandas et matplotlib).

## Étape 1 : deux visualisations, deux conclusions

### Graphique A : émissions totales

![Graphique A : émissions totales en 2024](A_total.png)

Avec les émissions totales, la Chine est très loin devant : environ 12 400 millions de tonnes, soit 32 % des émissions mondiales. Les États-Unis (13 %) et l'Inde (8 %) suivent. Les cinq premiers pays pèsent à eux seuls 60 % du total. La conclusion est que la Chine est le pays qui pollue le plus.

### Graphique B : émissions par habitant

![Graphique B : émissions par habitant en 2024](images/B_par_habitant.png)

Avec les mêmes données divisées par la population, le classement change. Le Qatar est en tête avec environ 33 tonnes par habitant, devant Bahreïn et le Koweït : six des dix premiers sont des pays du Golfe. La Chine n'est plus que 20ᵉ sur 159 (8,7 t), les États-Unis sont 9ᵉ (14,2 t) et l'Inde 88ᵉ (2,2 t).

Les deux graphiques utilisent les mêmes données mais ne donnent pas la même réponse à « qui pollue le plus ? » : le choix de l'indicateur (total ou par habitant) change la conclusion.

## Étape 2 : influence de l'échelle et de la période

### L'échelle

![Graphique C : axe tronqué contre axe complet](images/C_axe_tronque.png)

Ce graphique montre les quatre premiers pays du graphique A deux fois : à gauche l'axe démarre à 1 500, à droite il démarre à 0. Les valeurs sont les mêmes, mais sur l'axe tronqué la barre de l'Inde paraît 5,8 fois plus haute que celle de la Russie, alors que l'écart réel est de 1,8 fois. Couper l'axe exagère les écarts.

### La période

![Graphique D : émissions cumulées depuis 1850](images/D_cumul_1850.png)

On garde les émissions totales, mais on les additionne depuis 1850 au lieu de regarder seulement 2024. Les États-Unis passent en tête avec environ 434 milliards de tonnes (23,6 % du total mondial cumulé) contre 286 pour la Chine (15,5 %). L'Allemagne, le Royaume-Uni et la France entrent dans le classement, et l'Inde n'est que 7ᵉ. Comme le réchauffement dépend du CO₂ accumulé dans l'atmosphère, la période choisie change la part de responsabilité de chaque pays.

## Étape 3 : limites et risques de mauvaise interprétation

### Limites des données

- La colonne `co2` compte les énergies fossiles (charbon, pétrole, gaz), le ciment et le torchage. Elle ne compte pas la déforestation ni l'usage des sols : des pays comme le Brésil ou l'Indonésie sont donc sous-estimés.
- Ce sont des émissions de production : on compte ce qui est émis sur le territoire du pays, pas les produits importés. En 2024, la France passe de 3,9 à 6,0 tonnes par habitant quand on ajoute ses importations.
- Les données de 2025 ne contiennent pas les émissions de consommation, j'ai donc pris 2024.
- Les chiffres anciens sont des estimations reconstruites, moins fiables que les chiffres récents, et le fichier ne donne aucune marge d'erreur.
- Pour le classement par habitant, j'ai retiré les pays de moins d'un million d'habitants.

### Risques de mauvaise interprétation

- Le choix de l'indicateur change le message : la Chine est première en total mais 20ᵉ par habitant.
- Le choix de la période change aussi le message : la Chine est première en 2024, mais les États-Unis sont premiers depuis 1850.
- Un axe qui ne commence pas à zéro exagère les écarts.
- Un titre accusateur (« les plus gros pollueurs du monde ») ou vague donne la conclusion au lecteur au lieu de lui montrer les données.
- Une couleur d'alerte comme l'orange vif évoque le danger alors qu'elle ne code aucune information.
- Une part dans le total ne tient pas compte de la taille du pays : la Chine a 17 % de la population mondiale, le Qatar à peine 3 millions d'habitants.

## Étape 4 : version améliorée

![Version améliorée](images/F_version_amelioree.png)

Ce graphique remplace les quatre précédents. On garde les 10 plus gros émetteurs de 2024 et on affiche côte à côte trois indicateurs : la part des émissions mondiales en 2024, les tonnes par habitant et la part des émissions cumulées depuis 1850.

### Règles GoldenViz appliquées

Les numéros viennent de la [synthèse des 25 règles](https://goldenviz.org/fr/summary.html).

1. **Titre clair (règle 1)** : le titre dit ce qu'on voit (trois indicateurs, trois classements) sans accuser un pays, et la source et la définition des données sont écrites sous le graphique.
2. **Clarté des unités (règle 3)** : chaque panneau indique son unité (% du total mondial, tonnes de CO₂ par habitant).
3. **Contexte d'annotation (règle 5)** : une ligne indique la moyenne mondiale (4,7 t par habitant) pour voir qui est au-dessus ou en dessous.
4. **Étiquetage direct (règle 9)** : la valeur est écrite au bout de chaque barre.
5. **Éviter le chartjunk (règle 10)** : on a retiré l'axe, les graduations et la grille, et remplacé l'orange d'alerte par un seul vert-bleu neutre.
6. **Trier les barres (règle 12)** : les pays sont classés par émissions totales 2024, dans le même ordre dans les trois panneaux pour suivre un pays d'un panneau à l'autre.
7. **Précision décimale (règle 14)** : une seule décimale partout, assez précis sans fausse précision.
8. **Échelle appropriée (règle 17)** : toutes les barres partent de 0, les écarts sont respectés.

### Interprétation

La Chine émet un tiers du CO₂ mondial, mais un Chinois émet moins qu'un Américain, un Russe, un Sud-Coréen ou un Iranien. Les États-Unis sont deuxièmes en 2024 mais premiers sur l'histoire. L'Inde est troisième en total alors qu'un Indien émet moins de la moitié de la moyenne mondiale. L'Allemagne ne représente que 1,5 % des émissions de 2024, mais 5,2 % de celles cumulées depuis 1850. L'Arabie saoudite pèse peu dans le total mais a les émissions par habitant les plus élevées des dix pays.

## Conclusion

Il n'y a pas une seule réponse à la question « quels pays contribuent le plus aux émissions de CO₂ ? ». En total et sur l'année 2024, c'est la Chine. Sur l'histoire, ce sont les États-Unis. Par habitant, ce sont les pays du Golfe. Un graphique honnête montre plusieurs indicateurs, commence à zéro, indique ses unités et sa source, et laisse le lecteur comparer au lieu de lui imposer une conclusion.

Il n'y a pas une seule réponse à la question « quels pays contribuent le plus aux émissions de CO₂ ? ». En total et sur l'année 2024, c'est la Chine. Sur l'histoire, ce sont les États-Unis. Par habitant, ce sont les pays du Golfe. Un graphique honnête montre plusieurs indicateurs, commence à zéro, indique ses unités et sa source, et laisse le lecteur comparer au lieu de lui imposer une conclusion.
