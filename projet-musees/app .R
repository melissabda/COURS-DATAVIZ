# =====================================================================
# Fréquentation des musées de France — tableau de bord Shiny
# Question : comment la fréquentation des musées a-t-elle évolué et
# quelles différences observe-t-on entre les établissements ?
# Dépendances à installer une fois : install.packages(c("shiny", "bslib", "dplyr", "tidyr", "ggplot2", "scales", "tibble"))
# Lancer : shiny::runApp()   (depuis le dossier contenant app.R et le CSV)
# =====================================================================
# Installation des dépendances à faire une seule fois dans la console si nécessaire.
# install.packages(c("shiny", "bslib", "dplyr", "tidyr", "ggplot2", "scales", "tibble"))
library(shiny)
library(bslib)
library(dplyr)
library(tidyr)
library(ggplot2)
library(scales)
library(tibble)

CSV <- "ENTREES_ET_CATEGORIES_DE_PUBLIC.csv"

# ---- Couleurs : une couleur = un seul sens dans toute l'application ----
COL_MAIN <- "#1F2A5A"  # indigo : nombre d'entrées
COL_CTX  <- "#B5BAC6"  # gris : point de comparaison / stable
COL_UP   <- "#12A38F"  # turquoise : hausse
COL_DOWN <- "#E8574A"  # corail : baisse
COL_PAID <- "#3B6FD8"  # bleu : entrées payantes
COL_FREE <- "#F2A93B"  # ambre : entrées gratuites

# ---- Taille d'un musée (même définition partout) ----
CL <- c("Petits", "Moyens", "Grands")
CL_DEF <- c(Petits = "moins de 10 000 entrées", Moyens = "10 000 à 99 999 entrées", Grands = "100 000 entrées et plus")
CL_COURT <- c(Petits = "< 10 000 entrées", Moyens = "10 000 à 99 999", Grands = "100 000 entrées et plus")
classer <- function(x) cut(x, breaks = c(0, 1e4, 1e5, Inf), right = FALSE, include.lowest = TRUE, labels = CL)

# ---- Profil de gratuité d'un musée ----
PROFILS <- c("Plutôt payants", "Mixtes", "Plutôt gratuits")
PROFIL_COL <- c("Plutôt payants" = COL_PAID, "Mixtes" = COL_CTX, "Plutôt gratuits" = COL_FREE)
PROFIL_DEF <- c("Plutôt payants" = "moins d'un tiers\nd'entrées gratuites", "Mixtes" = "entre un tiers\net deux tiers",
                "Plutôt gratuits" = "plus de deux tiers\nd'entrées gratuites")

# =====================================================================
# 1. DONNÉES
# =====================================================================
charger <- function(path) {
  if (!file.exists(path)) {
    stop(
      paste0("Fichier de données introuvable : ", path,
             "\nPlace le CSV dans le même dossier que app.R, ou modifie la variable CSV."),
      call. = FALSE
    )
  }

  raw <- read.csv2(path, stringsAsFactors = FALSE,
                   na.strings = c("", "NA"), encoding = "UTF-8",
                   check.names = FALSE)

  requis <- c("IDPatrimostat", "annee", "total", "payant", "gratuit",
              "region", "ville", "nom_du_musee")
  absentes <- setdiff(requis, names(raw))
  if (length(absentes) > 0) {
    stop(paste("Colonnes absentes du CSV :", paste(absentes, collapse = ", ")),
         call. = FALSE)
  }

  raw$IDPatrimostat <- as.character(raw$IDPatrimostat)
  raw$annee <- suppressWarnings(as.integer(raw$annee))
  # Les colonnes de fréquentation doivent être numériques pour les calculs.
  vers_numerique <- function(x) {
    x <- trimws(as.character(x))
    x <- gsub("[[:space:]]", "", x)
    x <- sub(",", ".", x, fixed = TRUE)
    suppressWarnings(as.numeric(x))
  }
  raw$total <- vers_numerique(raw$total)
  raw$payant <- vers_numerique(raw$payant)
  raw$gratuit <- vers_numerique(raw$gratuit)

  q <- list(lignes = nrow(raw), doublons = nrow(raw) - nrow(distinct(raw)))
  df <- distinct(raw)
  q$conflits <- sum(duplicated(df[c("IDPatrimostat", "annee")]))

  df <- df |>
    filter(!is.na(IDPatrimostat), !is.na(annee), !is.na(total)) |>
    arrange(desc(total)) |> # en cas de conflit, on conserve la valeur la plus haute
    distinct(IDPatrimostat, annee, .keep_all = TRUE) |>
    mutate(
      declarant = total > 0,
      region = ifelse(is.na(region) | trimws(region) == "", "Région inconnue", region),
      ville = ifelse(is.na(ville) | trimws(ville) == "", "ville inconnue", ville),
      nom_du_musee = ifelse(is.na(nom_du_musee) | trimws(nom_du_musee) == "",
                            "Musée sans nom", trimws(nom_du_musee)),
      ville_t = gsub("(^|[ -])([a-z])", "\\1\\U\\2", tolower(ville), perl = TRUE),
      label = paste0(nom_du_musee, " (", ville_t, ")")
    ) |>
    group_by(label) |>
    mutate(label = if (n_distinct(IDPatrimostat) > 1)
      paste0(label, " · ", IDPatrimostat) else label) |>
    ungroup()

  if (nrow(df) == 0) {
    stop("Le fichier ne contient aucune ligne exploitable après lecture.", call. = FALSE)
  }
  q$zeros <- sum(!df$declarant)
  list(df = df, q = q)
}

D <- charger(CSV); df <- D$df; Q <- D$q
YEARS   <- sort(unique(df$annee))
REGIONS <- sort(unique(df$region))
LABELS  <- sort(unique(df$label))

fmt_n  <- function(x) label_number(big.mark = " ", decimal.mark = ",", accuracy = 1)(x)
fmt_sg <- function(x) paste0(ifelse(x > 0, "+", ""), fmt_n(x))
fmt_m1 <- function(x) vapply(x, function(v) format(round(v / 1e6, 1), decimal.mark = ",", nsmall = 1), "")
fmt_e  <- function(x) ifelse(x >= 1e6, paste0(fmt_m1(x), " M"), fmt_n(x))
fmt_p  <- function(x, signe = TRUE) {
  vapply(x, function(v) {
    s <- format(round(v, 1), decimal.mark = ",", nsmall = 1)
    paste0(if (signe && v > 0) "+" else "", s, " %")
  }, "")
}
fmt_p0 <- function(x) paste0(round(x), " %")
court  <- function(x, n = 44) ifelse(nchar(x) > n, paste0(substr(x, 1, n - 1), "…"), x)
pluriel <- function(n, un, plusieurs) ifelse(n > 1, plusieurs, un)
fmt_ps <- function(x) paste0(ifelse(x > 0, "+", ""), round(x), " %")   # variation arrondie, ex. +6 %
# Étiquette courte « nom tronqué (Ville) » ; deux musées de même étiquette sont numérotés
court_label <- function(x, n = 30) {
  base <- sub(" · .*$", "", x)
  ville <- ifelse(grepl("\\([^()]*\\)$", base), sub("^.*\\(([^()]*)\\)$", "(\\1)", base), "")
  nom <- trimws(sub("\\s*\\([^()]*\\)$", "", base))
  e <- trimws(paste0(court(nom, n), " ", ville))
  dup <- duplicated(e) | duplicated(e, fromLast = TRUE)
  e[dup] <- paste0(e[dup], " · site ", ave(seq_along(e), e, FUN = seq_along)[dup])
  e
}

# Musées qui ont déclaré des entrées CHAQUE année de la période : on compare ainsi des années
# avec exactement les mêmes musées.
musees_suivis <- function(d, years) {
  d |> filter(annee %in% years, declarant) |>
    group_by(IDPatrimostat) |> summarise(n = n_distinct(annee), .groups = "drop") |>
    filter(n == length(years)) |> pull(IDPatrimostat)
}

# ---- Thèmes de graphiques ----
theme_musee <- function() {
  theme_minimal(base_size = 14) +
    theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
          legend.position = "top", legend.title = element_blank(),
          axis.text = element_text(colour = "#333333"), axis.title = element_text(colour = "#555555"),
          plot.margin = margin(8, 14, 8, 8), axis.title.x = element_text(margin = margin(t = 8), colour = "#555555"))
}
theme_barres <- function() {
  theme_musee() + theme(panel.grid.major.y = element_blank(),
                        panel.grid.major.x = element_line(colour = "#E6E8EE"))
}
covid <- function(years) {
  if (!(2020 %in% years)) return(NULL)
  fin <- if (2021 %in% years) 2021.5 else 2020.5
  list(annotate("rect", xmin = 2019.5, xmax = fin, ymin = -Inf, ymax = Inf, fill = "black", alpha = 0.06),
       annotate("text", x = (2019.5 + fin) / 2, y = Inf, label = "Crise sanitaire", vjust = 1.6,
                size = 3.8, colour = "grey35"))
}

# =====================================================================
# 2. INTERFACE
# =====================================================================
CSS <- "
body { background:#F5F6FA; }
.well { background:#EEF1FB; border:none; }
.hero { background:linear-gradient(120deg,#1F2A5A 0%,#3B6FD8 100%); color:#fff; padding:1.2rem 1.5rem;
        border-radius:10px; margin-bottom:1rem; }
.hero h3 { margin:0 0 .6rem 0; font-weight:700; font-size:1.35rem; }
.hero p { margin:0 0 .5rem 0; font-size:1.02rem; line-height:1.45; }
.hero .tag { display:inline-block; background:#F2A93B; color:#1F2A5A; font-weight:700; border-radius:4px;
             padding:0 .45rem; margin-right:.5rem; font-size:.82rem; }
.kpis { display:flex; gap:.8rem; flex-wrap:wrap; margin-bottom:1rem; }
.kpi { flex:1 1 190px; background:#fff; border-radius:10px; padding:.8rem 1rem; border-top:5px solid var(--c);
       box-shadow:0 1px 4px rgba(0,0,0,.08); }
.kpi .v { font-size:1.9rem; font-weight:700; color:var(--c); line-height:1.1; }
.kpi .l { font-size:.88rem; color:#555; margin-top:.2rem; }
.nav-tabs { margin-bottom:1rem; border-bottom:2px solid #D9DDEB; }
.nav-tabs .nav-link { color:#1F2A5A; font-weight:600; }
.nav-tabs .nav-link.active { color:#1F2A5A; border-color:#D9DDEB #D9DDEB #F5F6FA; border-bottom:3px solid #F2A93B; background:#F5F6FA; }
.box { background:#fff; border-radius:10px; box-shadow:0 1px 4px rgba(0,0,0,.08); margin-bottom:1rem; overflow:hidden; }
.box-h { font-weight:600; color:#1F2A5A; padding:.6rem 1rem; border-bottom:3px solid #F2A93B; }
.box-b { padding:.5rem .8rem .8rem .8rem; }
.lecture { background:#FFF8EA; border-left:5px solid #F2A93B; padding:.7rem 1rem; border-radius:6px; margin-bottom:1rem; line-height:1.45; }
.question { color:#555; font-style:italic; margin-bottom:.6rem; }
.sidebar-note { font-size:.85rem; color:#555; }
"

box <- function(titre, ...) div(class = "box", div(class = "box-h", titre), div(class = "box-b", ...))

ui <- fluidPage(
  theme = bs_theme(version = 5, primary = COL_MAIN, secondary = COL_FREE),
  tags$head(tags$style(HTML(CSS))),
  titlePanel(windowTitle = "Les musées de France", title = NULL),
  h2("🏛️ Les musées de France : combien de visiteurs, et où ?", style = "color:#1F2A5A;font-weight:700;margin:.6rem 0 1rem 0;font-size:1.6rem;"),
  sidebarLayout(
    sidebarPanel(
      width = 3,
      sliderInput("periode", "Période étudiée", min = min(YEARS), max = max(YEARS),
                  value = range(YEARS), step = 1, sep = ""),
      selectizeInput("regions", "Région (facultatif)", choices = REGIONS, multiple = TRUE,
                     options = list(placeholder = "Toutes les régions")),
      hr(),
      p(class = "sidebar-note",
        "Pour comparer des années entre elles, on ne garde que les musées qui ont déclaré des entrées",
        tags$b("toutes les années"), "de la période. Détail dans l'onglet « Conclusion et méthode ».")
    ),
    mainPanel(
      width = 9,
      uiOutput("hero"),
      uiOutput("kpis"),
      tabsetPanel(
        id = "onglet",
        tabPanel("1 · Évolution",
          div(class = "question", "Combien de visiteurs les musées ont-ils accueillis, année après année ?"),
          uiOutput("lecture_evo"),
          fluidRow(
            column(6, box("Entrées par année (millions)", plotOutput("p_courbe", height = 400))),
            column(6, box("Évolution d'une année à l'autre", plotOutput("p_var", height = 400)))
          )
        ),
        tabPanel("2 · Qui attire le plus ?",
          div(class = "question", "Les musées reçoivent-ils tous autant de visiteurs ?"),
          uiOutput("lecture_conc"),
          fluidRow(
            column(6, box("Les 15 musées les plus visités", plotOutput("p_top", height = 520))),
            column(6, box("Poids des petits, moyens et grands musées", plotOutput("p_conc", height = 520)))
          )
        ),
        tabPanel("3 · Qui progresse ?",
          div(class = "question", "Tous les musées évoluent-ils dans le même sens ?"),
          uiOutput("lecture_prog"),
          fluidRow(
            column(6, box("Combien de musées gagnent ou perdent des visiteurs ?", plotOutput("p_dist", height = 400))),
            column(6, box("Évolution selon la taille du musée", plotOutput("p_taille", height = 400)))
          ),
          sliderInput("n_gp", "Gagnants et perdants : nombre de musées de chaque côté", min = 3, max = 10, value = 6, step = 1),
          uiOutput("lecture_gp"),
          box("Les musées qui gagnent et qui perdent le plus d'entrées", plotOutput("p_gp", height = "auto"))
        ),
        tabPanel("4 · Payant ou gratuit ?",
          div(class = "question", "La gratuité change-t-elle la trajectoire des musées ?"),
          uiOutput("lecture_grat"),
          fluidRow(
            column(6, box("Part des entrées gratuites, année par année", plotOutput("p_pay", height = 400))),
            column(6, box("Évolution selon la part de gratuité du musée", plotOutput("p_profil", height = 400)))
          )
        ),
        tabPanel("5 · Régions",
          div(class = "question", "Les régions évoluent-elles de la même façon ?"),
          sliderInput("min_n", "Afficher les régions comptant au moins … musées", min = 1, max = 30, value = 5, step = 1),
          uiOutput("lecture_reg"),
          box("Évolution des entrées entre le début et la fin de la période, par région", plotOutput("p_reg", height = "auto"))
        ),
        tabPanel("6 · Un musée",
          div(class = "question", "Et pour un musée en particulier ?"),
          selectizeInput("musee", "Choisir un musée", choices = NULL, width = "100%"),
          box("Entrées par année", plotOutput("p_fiche", height = 400))
        ),
        tabPanel("Conclusion et méthode", uiOutput("methode"))
      )
    )
  )
)

# =====================================================================
# 3. SERVEUR
# =====================================================================
server <- function(input, output, session) {

  updateSelectizeInput(session, "musee", choices = LABELS, server = TRUE,
                       selected = if (any(grepl("Louvre", LABELS, ignore.case = TRUE))) {
                         LABELS[grep("Louvre", LABELS, ignore.case = TRUE)[1]]
                       } else if (length(LABELS) > 0) LABELS[1] else character(0))

  period <- reactive(seq(input$periode[1], input$periode[2]))
  y0 <- reactive(min(period())); y1 <- reactive(max(period()))
  suivis <- reactive(musees_suivis(df, period()))
  une_annee <- reactive(y0() == y1())

  d_sel <- reactive({
    d <- df |> filter(annee %in% period(), declarant)
    if (length(input$regions)) d <- d |> filter(region %in% input$regions)
    d
  })
  d_suivi <- reactive(d_sel() |> filter(IDPatrimostat %in% suivis()))

  serie <- reactive({
    validate(need(nrow(d_suivi()) > 0, "Aucun musée n'a déclaré des entrées toutes les années de cette sélection : élargissez la région ou raccourcissez la période."))
    d_suivi() |> group_by(annee) |> summarise(entrees = sum(total), .groups = "drop") |>
      right_join(tibble(annee = period()), by = "annee") |> arrange(annee)
  })
  n_suivis <- reactive(n_distinct(d_suivi()$IDPatrimostat))

  # Entrées de la dernière année, tous les musées qui ont déclaré
  cur_y1 <- reactive({
    x <- d_sel() |> filter(annee == y1()) |> group_by(IDPatrimostat, label) |>
      summarise(total = sum(total), payant = sum(payant, na.rm = TRUE), gratuit = sum(gratuit, na.rm = TRUE),
                .groups = "drop") |> arrange(desc(total))
    validate(need(nrow(x) > 0, "Aucun musée n'a déclaré d'entrées pour la dernière année dans cette sélection."))
    x
  })

  # Un musée = une ligne : entrées au début, à la fin, moyenne sur la période (musées suivis)
  mus_all <- reactive({
    validate(need(!une_annee(), "Choisissez au moins deux années différentes."),
             need(length(suivis()) > 0, "Aucun musée n'a déclaré des entrées toutes les années de cette période."))
    df |> filter(IDPatrimostat %in% suivis(), declarant, annee %in% period()) |>
      group_by(IDPatrimostat, label, region) |>
      summarise(v0 = sum(total[annee == y0()]), v1 = sum(total[annee == y1()]), moy = mean(total), .groups = "drop") |>
      mutate(diff = v1 - v0, var = (v1 / v0 - 1) * 100, classe = classer(moy))
  })
  mus <- reactive({
    m <- mus_all()
    if (length(input$regions)) m <- m |> filter(region %in% input$regions)
    validate(need(nrow(m) > 0, "Aucun musée suivi dans cette sélection."))
    m
  })

  pay_part <- reactive({
    d_suivi() |> group_by(annee) |>
      summarise(p = sum(payant, na.rm = TRUE), g = sum(gratuit, na.rm = TRUE), .groups = "drop") |>
      mutate(part = ifelse((p + g) > 0, g / (p + g) * 100, NA_real_))
  })

  # ---------------- Bandeau : la réponse en deux phrases ----------------
  output$hero <- renderUI({
    if (une_annee())
      return(div(class = "hero", h3("Comment la fréquentation des musées a-t-elle évolué ?"),
                 p("Choisissez au moins deux années pour voir une évolution.")))
    s <- serie(); m <- mus(); cc <- cur_y1()
    a <- s$entrees[s$annee == y0()]; b <- s$entrees[s$annee == y1()]
    bas <- s$annee[which.min(s$entrees)]
    g <- cc |> filter(total >= 1e5)
    div(class = "hero",
        h3("Comment la fréquentation des musées a-t-elle évolué, et quelles différences entre musées ?"),
        p(span(class = "tag", "ÉVOLUTION"),
          paste0("Sur les ", n_suivis(), " musées qui ont déclaré toutes les années, les entrées passent de ", fmt_m1(a),
                 " millions en ", y0(), " à ", fmt_m1(b), " millions en ", y1(), " (", fmt_p((b / a - 1) * 100),
                 "). L'année la plus basse est ", bas, " (", fmt_m1(min(s$entrees)), " millions)",
                 if (bas %in% c(2020, 2021)) ", pendant la crise sanitaire." else ".")),
        p(span(class = "tag", "DIFFÉRENCES"),
          paste0(nrow(g), " musées sur ", nrow(cc), " (ceux de plus de 100 000 entrées) reçoivent ",
                 fmt_p0(sum(g$total) / sum(cc$total) * 100), " des entrées de ", y1(), ". Et ",
                 fmt_p0(mean(m$diff < 0) * 100), " des musées suivis ont moins d'entrées en ", y1(), " qu'en ", y0(), ".")))
  })

  kpi <- function(valeur, label, couleur)
    div(class = "kpi", style = paste0("--c:", couleur), div(class = "v", valeur), div(class = "l", label))

  output$kpis <- renderUI({
    if (une_annee()) return(NULL)
    cc <- cur_y1(); s <- serie(); m <- mus()
    a <- s$entrees[s$annee == y0()]; b <- s$entrees[s$annee == y1()]; evo <- (b / a - 1) * 100
    div(class = "kpis",
        kpi(paste0(fmt_m1(sum(cc$total)), " M"), paste0("d'entrées en ", y1(), " (tous les musées qui ont déclaré)"), COL_MAIN),
        kpi(fmt_p(evo), paste0("d'entrées entre ", y0(), " et ", y1(), " (mêmes musées)"), if (evo >= 0) COL_UP else COL_DOWN),
        kpi(fmt_p0(mean(m$diff < 0) * 100), paste0("des musées ont moins d'entrées en ", y1(), " qu'en ", y0()), COL_DOWN),
        kpi(fmt_p0(sum(head(cc$total, 10)) / sum(cc$total) * 100), paste0("des entrées de ", y1(), " pour les 10 premiers musées au maximum"), COL_FREE))
  })

  # ---------------- 1 · Évolution ----------------
  var_annuelle <- reactive({
    serie() |> mutate(var = (entrees / lag(entrees) - 1) * 100) |> filter(!is.na(var))
  })

  output$lecture_evo <- renderUI({
    s <- serie(); v <- var_annuelle()
    if (nrow(v) < 1) return(NULL)
    a <- s$entrees[s$annee == y0()]; b <- s$entrees[s$annee == y1()]
    bas <- v[which.min(v$var), ]; haut <- v[which.max(v$var), ]
    div(class = "lecture", tags$b("Ce qu'on voit : "),
        paste0("sur les ", n_suivis(), " musées présents chaque année, les entrées passent de ", fmt_m1(a), " à ", fmt_m1(b),
               " millions entre ", y0(), " et ", y1(), " (", fmt_p((b / a - 1) * 100), "). La plus forte baisse d'une année à l'autre est ",
               bas$annee - 1, " → ", bas$annee, " (", fmt_p(bas$var), "), la plus forte hausse ", haut$annee - 1, " → ", haut$annee,
               " (", fmt_p(haut$var), ")."))
  })

  gg_courbe <- reactive({
    s <- serie()
    ggplot(s, aes(annee, entrees / 1e6)) + covid(period()) +
      geom_line(colour = COL_MAIN, linewidth = 1.3) + geom_point(colour = COL_MAIN, size = 3) +
      geom_label(aes(label = fmt_m1(entrees)), vjust = -0.6, size = 4, colour = COL_MAIN, fill = alpha("white", 0.85), label.size = 0) +
      scale_x_continuous(breaks = period()) +
      scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.15))) +
      labs(x = NULL, y = "Entrées (millions)") + theme_musee()
  })
  output$p_courbe <- renderPlot(gg_courbe(), res = 96)

  gg_var <- reactive({
    v <- var_annuelle() |> mutate(sens = ifelse(var >= 0, "Hausse", "Baisse"))
    validate(need(nrow(v) > 0, "Choisissez au moins deux années."))
    ggplot(v, aes(annee, var)) + covid(period()) +
      geom_hline(yintercept = 0, linewidth = 0.8) +
      geom_line(colour = COL_CTX, linewidth = 1) +
      geom_point(aes(colour = sens), size = 3.4) +
      geom_text(aes(label = fmt_ps(var), colour = sens, vjust = ifelse(var >= 0, -1, 1.9)), size = 3.9, show.legend = FALSE) +
      scale_colour_manual(values = c(Hausse = COL_UP, Baisse = COL_DOWN)) +
      scale_x_continuous(breaks = v$annee) +
      scale_y_continuous(expand = expansion(mult = c(0.15, 0.2)), labels = function(x) paste0(x, " %")) +
      labs(x = "Année d'arrivée", y = "Variation sur un an") +
      theme_musee() + theme(legend.position = "none")
  })
  output$p_var <- renderPlot(gg_var(), res = 96)

  # ---------------- 2 · Qui attire le plus ? ----------------
  conc <- reactive({
    cur_y1() |> mutate(classe = classer(total)) |>
      group_by(classe) |> summarise(musees = n(), entrees = sum(total), .groups = "drop") |>
      mutate(pm = musees / sum(musees) * 100, pe = entrees / sum(entrees) * 100)
  })

  output$lecture_conc <- renderUI({
    t <- conc(); cc <- cur_y1()
    g <- t[t$classe == "Grands", ]; p <- t[t$classe == "Petits", ]
    top1 <- cc[1, ]
    txt <- paste0("en ", y1(), ", le musée le plus visité est « ", top1$label, " » (", fmt_e(top1$total), " entrées). ",
                  paste0("Les ", min(10, nrow(cc)), " premiers musées reçoivent ", fmt_p0(sum(head(cc$total, 10)) / sum(cc$total) * 100), " de toutes les entrées. "))
    if (nrow(g) && nrow(p))
      txt <- paste0(txt, "Les ", g$musees, " grands musées sont ", fmt_p0(g$pm), " des musées mais reçoivent ", fmt_p0(g$pe),
                    " des entrées ; les ", p$musees, " petits musées sont ", fmt_p0(p$pm), " des musées et ne reçoivent que ",
                    fmt_p0(p$pe), " des entrées.")
    div(class = "lecture", tags$b("Ce qu'on voit : "), txt)
  })

  gg_top <- reactive({
    x <- cur_y1() |> slice_max(total, n = 15, with_ties = FALSE) |>
      mutate(gratuit = pmax(total - payant, 0))
    noms <- setNames(court_label(x$label, 30), x$IDPatrimostat)
    ordre <- x |> arrange(total) |> pull(IDPatrimostat)
    l <- x |> select(IDPatrimostat, total, Payantes = payant, Gratuites = gratuit) |>
      pivot_longer(c(Payantes, Gratuites), names_to = "type", values_to = "e") |>
      mutate(type = factor(type, levels = c("Gratuites", "Payantes")),
             id = factor(IDPatrimostat, levels = ordre))
    ggplot(l, aes(e / 1e6, id, fill = type)) +
      geom_col(width = 0.75) +
      geom_text(data = distinct(l, id, total), aes(total / 1e6, id, label = fmt_e(total)), inherit.aes = FALSE,
                hjust = -0.12, size = 3.7) +
      scale_fill_manual(values = c(Payantes = COL_PAID, Gratuites = COL_FREE), breaks = c("Payantes", "Gratuites")) +
      scale_y_discrete(labels = noms) +
      scale_x_continuous(expand = expansion(mult = c(0, 0.3))) +
      labs(x = "Millions d'entrées", y = NULL) +
      theme_barres()
  })
  output$p_top <- renderPlot(gg_top(), res = 96)

  gg_conc <- reactive({
    t <- conc() |>
      mutate(classe = paste0(classe, "\n", CL_COURT[as.character(classe)], "\n", musees, " ", pluriel(musees, "musée", "musées")),
             classe = factor(classe, levels = unique(classe))) |>
      select(classe, `Part des musées` = pm, `Part des entrées` = pe) |>
      pivot_longer(-classe, names_to = "mesure", values_to = "valeur") |>
      mutate(mesure = factor(mesure, levels = c("Part des musées", "Part des entrées")))
    ggplot(t, aes(classe, valeur, fill = mesure)) +
      geom_col(position = position_dodge(0.8), width = 0.7) +
      geom_text(aes(label = fmt_p0(valeur)), position = position_dodge(0.8), vjust = -0.5, size = 4) +
      scale_fill_manual(values = c("Part des musées" = COL_CTX, "Part des entrées" = COL_MAIN)) +
      scale_y_continuous(limits = c(0, 105), breaks = seq(0, 100, 25), labels = function(x) paste0(x, " %")) +
      labs(x = paste0("Taille d'après les entrées de ", y1()), y = NULL) + theme_musee()
  })
  output$p_conc <- renderPlot(gg_conc(), res = 96)

  # ---------------- 3 · Qui progresse ? ----------------
  SEUIL <- 20  # un musée est « stable » s'il varie de moins de 20 %

  dist <- reactive({
    m <- mus()
    m |> mutate(cat = case_when(var <= -SEUIL ~ "baisse", var >= SEUIL ~ "hausse", TRUE ~ "stable")) |>
      count(cat) |> complete(cat = c("baisse", "stable", "hausse"), fill = list(n = 0)) |>
      mutate(pct = n / sum(n) * 100)
  })

  taille_evo <- reactive({
    mus() |> group_by(classe) |>
      summarise(n = n(), v0 = sum(v0), v1 = sum(v1), hausse = mean(diff > 0) * 100, .groups = "drop") |>
      mutate(variation = (v1 / v0 - 1) * 100)
  })

  output$lecture_prog <- renderUI({
    if (une_annee()) return(div(class = "lecture", "Choisissez au moins deux années."))
    d <- dist(); t <- taille_evo(); m <- mus()
    get <- function(k) d[d$cat == k, ]
    phr <- paste0(tolower(t$classe), " musées : ", fmt_p(t$variation), collapse = " ; ")
    div(class = "lecture", tags$b("Ce qu'on voit : "),
        paste0("entre ", y0(), " et ", y1(), ", ", get("hausse")$n, " musées gagnent plus de ", SEUIL, " % d'entrées (",
               fmt_p0(get("hausse")$pct), "), ", get("baisse")$n, " en perdent plus de ", SEUIL, " % (", fmt_p0(get("baisse")$pct),
               ") et ", get("stable")$n, " restent stables. Au total ", fmt_p0(mean(m$diff < 0) * 100),
               " des musées ont moins d'entrées qu'au début. Selon la taille, les entrées évoluent ainsi : ", phr, "."))
  })

  gg_dist <- reactive({
    d <- dist() |>
      mutate(lab = c(baisse = paste0("Baisse\nde plus de ", SEUIL, " %"),
                     stable = paste0("Stable\n(moins de ", SEUIL, " %)"),
                     hausse = paste0("Hausse\nde plus de ", SEUIL, " %"))[cat],
             lab = factor(lab, levels = lab[match(c("baisse", "stable", "hausse"), cat)]))
    ggplot(d, aes(lab, n, fill = cat)) +
      geom_col(width = 0.65) +
      geom_text(aes(label = paste0(n, " ", pluriel(n, "musée", "musées"), "\n(", fmt_p0(pct), ")")), vjust = -0.3, size = 4) +
      scale_fill_manual(values = c(baisse = COL_DOWN, stable = COL_CTX, hausse = COL_UP)) +
      scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.22))) +
      labs(x = paste0("Variation des entrées entre ", y0(), " et ", y1()), y = "Nombre de musées") +
      theme_musee() + theme(legend.position = "none")
  })
  output$p_dist <- renderPlot(gg_dist(), res = 96)

  gg_taille <- reactive({
    validate(need(!une_annee(), "Choisissez au moins deux années."))
    t <- taille_evo() |>
      mutate(sens = ifelse(variation >= 0, "Hausse", "Baisse"),
             etiquette = paste0(classe, "\n", CL_COURT[as.character(classe)], "\n", n, " ", pluriel(n, "musée", "musées")),
             etiquette = factor(etiquette, levels = unique(etiquette)))
    ggplot(t, aes(etiquette, variation, fill = sens)) +
      geom_col(width = 0.6) + geom_hline(yintercept = 0, linewidth = 0.8) +
      geom_text(aes(label = fmt_p(variation), vjust = ifelse(variation >= 0, -0.5, 1.4)), size = 4.4) +
      scale_fill_manual(values = c(Hausse = COL_UP, Baisse = COL_DOWN)) +
      scale_y_continuous(expand = expansion(mult = c(0.15, 0.25)), labels = function(v) paste0(v, " %")) +
      labs(x = "Taille d'après les entrées moyennes sur la période", y = paste0("Évolution ", y0(), " → ", y1())) +
      theme_musee() + theme(legend.position = "none")
  })
  output$p_taille <- renderPlot(gg_taille(), res = 96)

  gp <- reactive({
    m <- mus(); k <- input$n_gp
    bind_rows(slice_max(m, diff, n = k, with_ties = FALSE), slice_min(m, diff, n = k, with_ties = FALSE)) |>
      distinct(IDPatrimostat, .keep_all = TRUE)
  })

  output$lecture_gp <- renderUI({
    if (une_annee()) return(NULL)
    m <- mus(); mx <- m[which.max(m$diff), ]; mn <- m[which.min(m$diff), ]
    gains <- sum(m$diff[m$diff > 0]); pertes <- sum(m$diff[m$diff < 0])
    div(class = "lecture", tags$b("Ce qu'on voit : "),
        paste0("le musée qui gagne le plus d'entrées est « ", mx$label, " » (", fmt_sg(mx$diff), "), celui qui en perd le plus est « ",
               mn$label, " » (", fmt_sg(mn$diff), "). Au total, les musées en hausse gagnent ", fmt_m1(gains),
               " millions d'entrées et ceux en baisse en perdent ", fmt_m1(abs(pertes)),
               " millions : l'évolution d'ensemble est la différence entre les deux."))
  })

  gg_gp <- reactive({
    x <- gp() |> mutate(sens = ifelse(diff >= 0, "Hausse", "Baisse"))
    noms <- setNames(court_label(x$label, 40), x$IDPatrimostat)
    ggplot(x, aes(diff, reorder(IDPatrimostat, diff), fill = sens)) +
      geom_col(width = 0.75) + geom_vline(xintercept = 0, linewidth = 0.8) +
      geom_text(aes(label = fmt_sg(diff), hjust = ifelse(diff >= 0, -0.1, 1.1)), size = 3.9) +
      scale_fill_manual(values = c(Hausse = COL_UP, Baisse = COL_DOWN)) +
      scale_y_discrete(labels = noms) +
      scale_x_continuous(expand = expansion(mult = c(0.2, 0.2)), labels = label_number(big.mark = " ")) +
      labs(x = paste0("Entrées en ", y1(), " moins entrées en ", y0()), y = NULL) +
      theme_barres() + theme(legend.position = "none")
  })
  output$p_gp <- renderPlot(gg_gp(), res = 96, height = function() 110 + 34 * 2 * input$n_gp)

  # ---------------- 4 · Payant ou gratuit ? ----------------
  profil_evo <- reactive({
    ids <- d_suivi() |> group_by(IDPatrimostat) |>
      summarise(p = sum(payant, na.rm = TRUE), g = sum(gratuit, na.rm = TRUE), .groups = "drop") |>
      filter(p + g > 0) |>
      mutate(profil = cut(g / (p + g), c(-Inf, 1 / 3, 2 / 3, Inf), labels = PROFILS)) |>
      select(IDPatrimostat, profil)
    mus() |> inner_join(ids, by = "IDPatrimostat") |> group_by(profil) |>
      summarise(n = n(), v0 = sum(v0), v1 = sum(v1), .groups = "drop") |>
      mutate(variation = (v1 / v0 - 1) * 100)
  })

  output$lecture_grat <- renderUI({
    if (une_annee()) return(div(class = "lecture", "Choisissez au moins deux années."))
    pp <- pay_part(); pe <- profil_evo()
    g <- pe[pe$profil == "Plutôt gratuits", ]; p <- pe[pe$profil == "Plutôt payants", ]
    txt <- paste0("la part des entrées gratuites varie entre ", fmt_p0(min(pp$part)), " et ", fmt_p0(max(pp$part)), " selon l'année. ")
    if (nrow(g) && nrow(p))
      txt <- paste0(txt, "Entre ", y0(), " et ", y1(), ", les ", g$n, " musées plutôt gratuits voient leurs entrées évoluer de ",
                    fmt_p(g$variation), ", contre ", fmt_p(p$variation), " pour les ", p$n, " musées plutôt payants. ",
                    "C'est une association observée dans ces données, pas la preuve que la gratuité en est la cause.")
    div(class = "lecture", tags$b("Ce qu'on voit : "), txt)
  })

  gg_pay <- reactive({
    pp <- pay_part()
    ggplot(pp, aes(annee, part)) + covid(period()) +
      geom_line(colour = COL_FREE, linewidth = 1.3) + geom_point(colour = COL_FREE, size = 3) +
      geom_label(aes(label = fmt_p0(part)), vjust = -0.6, size = 4, colour = "#9A6200", fill = alpha("white", 0.85), label.size = 0) +
      scale_x_continuous(breaks = period()) +
      scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.18)), labels = function(x) paste0(x, " %")) +
      labs(x = NULL, y = "Part des entrées gratuites") + theme_musee()
  })
  output$p_pay <- renderPlot(gg_pay(), res = 96)

  gg_profil <- reactive({
    validate(need(!une_annee(), "Choisissez au moins deux années."))
    t <- profil_evo() |>
      mutate(etiquette = paste0(profil, "\n", PROFIL_DEF[as.character(profil)], "\n", n, " ", pluriel(n, "musée", "musées")),
             etiquette = factor(etiquette, levels = unique(etiquette[order(profil)])))
    ggplot(t, aes(etiquette, variation, fill = profil)) +
      geom_col(width = 0.6) + geom_hline(yintercept = 0, linewidth = 0.8) +
      geom_text(aes(label = fmt_p(variation), vjust = ifelse(variation >= 0, -0.5, 1.4)), size = 4.4) +
      scale_fill_manual(values = PROFIL_COL) +
      scale_y_continuous(expand = expansion(mult = c(0.15, 0.18)), labels = function(v) paste0(v, " %")) +
      labs(x = "Part d'entrées gratuites du musée sur la période", y = paste0("Évolution ", y0(), " → ", y1())) +
      theme_musee() + theme(legend.position = "none", axis.text.x = element_text(size = 11, lineheight = 0.95))
  })
  output$p_profil <- renderPlot(gg_profil(), res = 96)

  # ---------------- 5 · Régions ----------------
  reg <- reactive({
    x <- mus_all() |> group_by(region) |>
      summarise(v0 = sum(v0), v1 = sum(v1), n = n(), .groups = "drop") |>
      filter(n >= input$min_n) |>
      mutate(variation = (v1 / v0 - 1) * 100, sens = ifelse(variation >= 0, "Hausse", "Baisse"),
             etiquette = paste0(region, " (", n, " ", pluriel(n, "musée", "musées"), ")"))
    validate(need(nrow(x) > 0, "Aucune région n'a assez de musées : baissez le seuil."))
    x
  })

  output$lecture_reg <- renderUI({
    x <- reg(); h <- x[which.max(x$variation), ]; b <- x[which.min(x$variation), ]
    txt <- paste0("entre ", y0(), " et ", y1(), ", ", h$region, " progresse le plus (", fmt_p(h$variation), ", ", h$n,
                  " musées) et ", b$region, " progresse le moins (", fmt_p(b$variation), ", ", b$n, " musées). ")
    if (b$v1 < b$v0) {
      mm <- mus_all() |> filter(region == b$region); pm <- mm[which.min(mm$diff), ]
      if (pm$diff < 0)
        txt <- paste0(txt, "Dans cette région, la plus forte baisse individuelle est observée au musée « ", pm$label, " » (",
                      fmt_n(abs(pm$diff)), " entrées). Sa contribution à la baisse nette régionale est de ",
                      fmt_p0(pm$diff / (b$v1 - b$v0) * 100), ". ")
    }
    div(class = "lecture", tags$b("Ce qu'on voit : "),
        paste0(txt, "Le nombre de musées est écrit à côté de chaque nom : plus il est petit, moins le résultat est solide."))
  })

  gg_reg <- reactive({
    x <- reg()
    ggplot(x, aes(variation, reorder(etiquette, variation), fill = sens)) +
      geom_col(width = 0.75) + geom_vline(xintercept = 0, linewidth = 0.8) +
      geom_text(aes(label = fmt_p(variation), hjust = ifelse(variation >= 0, -0.1, 1.1)), size = 4) +
      scale_fill_manual(values = c(Hausse = COL_UP, Baisse = COL_DOWN)) +
      scale_x_continuous(expand = expansion(mult = c(0.15, 0.15)), labels = function(v) paste0(v, " %")) +
      labs(x = paste0("Évolution des entrées entre ", y0(), " et ", y1()), y = NULL) +
      theme_barres() + theme(legend.position = "none")
  })
  output$p_reg <- renderPlot(gg_reg(), res = 96, height = function() 110 + 38 * nrow(reg()))

  # ---------------- 6 · Un musée ----------------
  gg_fiche <- reactive({
    req(input$musee)
    m <- df |> filter(label == input$musee, declarant)
    validate(need(nrow(m) > 0, "Ce musée n'a déclaré aucune entrée."))
    manquantes <- setdiff(YEARS, m$annee)
    ggplot(m, aes(annee, total)) + covid(YEARS) +
      geom_line(colour = COL_MAIN, linewidth = 1.2) + geom_point(colour = COL_MAIN, size = 3) +
      geom_label(aes(label = fmt_e(total)), vjust = -0.6, size = 3.9, colour = COL_MAIN, fill = alpha("white", 0.85), label.size = 0) +
      scale_x_continuous(breaks = YEARS, limits = range(YEARS)) +
      scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.15)), labels = label_number(big.mark = " ")) +
      labs(x = NULL, y = "Entrées",
           caption = if (length(manquantes)) paste0("Pas de donnée déclarée en : ", paste(manquantes, collapse = ", "), ".") else NULL) +
      theme_musee()
  })
  output$p_fiche <- renderPlot(gg_fiche(), res = 96)

  # ---------------- Conclusion et méthode ----------------
  output$methode <- renderUI({
    regles <- data.frame(
      Règle = c("17 · Échelle appropriée", "18 · Type de graphique", "19 · Palette continue",
                "20 · Éviter les doubles axes", "21 · Base des aires", "22 · Rapport hauteur/largeur",
                "23 · Classes d'histogramme", "24 · Couleurs catégorielles", "25 · Référence zéro"),
      Application = c(
        "Toutes les barres et courbes d'entrées partent de 0 ; les parts vont de 0 à 100 %.",
        "Courbes pour le temps, barres pour comparer des musées, des tailles, des régions.",
        "Pas de carte ni de dégradé continu : seulement des couleurs catégorielles (non concerné).",
        "Un seul axe vertical par graphique ; entrées et pourcentages ne sont jamais superposés.",
        "Aucun graphique en aires : barres et courbes uniquement.",
        "Graphiques placés par deux, de même largeur et de même hauteur.",
        "Pas d'histogramme : les classes (petits, moyens, grands ; hausse, stable, baisse) sont fixes et annoncées.",
        "Une couleur garde un seul sens : bleu = payant, ambre = gratuit, turquoise = hausse, corail = baisse, indigo = entrées.",
        "Ligne zéro tracée sur tous les graphiques de variation (hausses et baisses)."),
      check.names = FALSE)
    resume <- NULL
    if (!une_annee()) {
      s <- serie(); m <- mus(); cc <- cur_y1(); t <- taille_evo(); pe <- profil_evo()
      a <- s$entrees[s$annee == y0()]; b <- s$entrees[s$annee == y1()]
      pt <- t[t$classe == "Petits", ]; gr <- t[t$classe == "Grands", ]
      pg <- pe[pe$profil == "Plutôt gratuits", ]; pp <- pe[pe$profil == "Plutôt payants", ]
      resume <- tagList(
        h4("En résumé"),
        tags$ol(
          tags$li(tags$b("Évolution : "), paste0("les entrées des ", n_suivis(), " musées suivis passent de ", fmt_m1(a), " à ",
                  fmt_m1(b), " millions (", fmt_p((b / a - 1) * 100), ") entre ", y0(), " et ", y1(),
                  ", avec un net recul pendant la crise sanitaire si 2020 fait partie de la période.")),
          tags$li(tags$b("Des musées très inégaux : "), paste0("les ", min(10, nrow(cc)), " premiers musées reçoivent ",
                  fmt_p0(sum(head(cc$total, 10)) / sum(cc$total) * 100), " des entrées de ", y1(), ".")),
          tags$li(tags$b("Une hausse qui n'est pas partagée : "), paste0(fmt_p0(mean(m$diff < 0) * 100),
                  " des musées suivis ont moins d'entrées en ", y1(), " qu'en ", y0(),
                  if (nrow(pt) && nrow(gr)) paste0(" ; les petits musées évoluent de ", fmt_p(pt$variation), ", les grands de ", fmt_p(gr$variation)) else "", ".")),
          if (nrow(pg) && nrow(pp))
            tags$li(tags$b("Gratuité : "), paste0("les musées plutôt gratuits évoluent de ", fmt_p(pg$variation), ", les plutôt payants de ",
                    fmt_p(pp$variation), ". Les deux groupes diffèrent aussi par d'autres aspects (taille, localisation) : l'écart n'est pas une preuve d'effet de la gratuité.")),
          tags$li(tags$b("Limites : "), "les données ne donnent ni la surface, ni les tarifs, ni les expositions : elles montrent des écarts, pas leurs causes.")))
    }
    tagList(
      resume,
      h4("Comment lire les chiffres"),
      tags$ul(
        tags$li(tags$b("Musées suivis :"), " musées qui ont déclaré des entrées toutes les années de la période choisie. ",
                "On les utilise pour comparer les années (courbe, évolutions, régions), car le nombre de musées qui déclarent change d'une année à l'autre."),
        tags$li(tags$b("Tous les musées qui ont déclaré :"), " utilisés pour les chiffres d'une seule année (classement, poids des grands musées)."),
        tags$li(tags$b("Petits, moyens, grands :"), " moins de 10 000 entrées, de 10 000 à 99 999, 100 000 entrées et plus. ",
                "Dans le graphique « poids », la taille vient des entrées de la dernière année ; dans les graphiques « évolution », de la moyenne sur la période."),
        tags$li(tags$b("Plutôt payants, mixtes, plutôt gratuits :"), " selon la part d'entrées gratuites du musée sur toute la période (moins d'un tiers, entre un tiers et deux tiers, plus de deux tiers).")),
      h4("Règles d'intégrité appliquées (règles 17 à 25)"),
      tags$table(class = "table table-sm",
                 tags$thead(tags$tr(tags$th("Règle"), tags$th("Application"))),
                 tags$tbody(lapply(seq_len(nrow(regles)), function(i)
                   tags$tr(tags$td(regles[i, 1]), tags$td(regles[i, 2]))))),
      h4("Qualité des données"),
      tags$ul(
        tags$li(paste(fmt_n(Q$lignes), "lignes brutes ;", Q$doublons, "doublons exacts supprimés.")),
        tags$li(paste(Q$conflits, "couple(s) musée-année en conflit : on garde la valeur la plus haute.")),
        tags$li(paste(fmt_n(Q$zeros), "lignes à total nul : considérées comme « n'a pas déclaré », exclues des calculs."))),
      p("Source : Ministère de la Culture, « Fréquentation des musées de France », data.gouv.fr."))
  })
}

shinyApp(ui, server)

