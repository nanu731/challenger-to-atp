# Separate owner-approved chart description. Never clear the original C4 gate.
source("R/audit_point_source_admission.R")

# State is fixed-player sets, games, points and server, always from Bonzi's side.
advance <- function(state, player) {
  s <- state[1:2]; g <- state[3:4]; p <- state[5:6]; server <- state[7]
  tb <- all(g == 6)
  if (tb) first <- if ((sum(p) + 1) %/% 2 %% 2 == 0) server else 3 - server
  p[player] <- p[player] + 1
  game <- p[player] >= (if (tb) 7 else 4) && p[player] - p[3-player] >= 2
  set <- FALSE
  if (game) {
    p[] <- 0
    g[player] <- g[player] + 1
    server <- 3 - (if (tb) first else server)
    set <- tb || (g[player] >= 6 && g[player] - g[3-player] >= 2)
  } else if (tb) {
    if (sum(p) %% 2 == 1) server <- 3 - server
  } else if (min(p) > 3) {
    p <- p - min(p) + 3
  }
  end <- NULL
  if (set) {
    end <- paste(g, collapse = "-")
    s[player] <- s[player] + 1
    g[] <- 0
  }
  list(state = c(s, g, p, server), game = game, end = end, match = s[player] == 2)
}

opportunities <- function(state) {
  branches <- lapply(1:2, function(i) advance(state, i))
  tb <- all(state[3:4] == 6)
  receiver <- 3 - state[7]
  bp <- if (!tb && branches[[receiver]]$game) receiver else 0
  sp <- which(vapply(branches, function(x) !is.null(x$end), logical(1)))
  mp <- which(vapply(branches, function(x) x$match, logical(1)))
  list(branches = branches, flags = c(bp = bp, sp = sum(sp), mp = sum(mp),
    union = as.integer(bp > 0 || length(sp) > 0), tiebreak = as.integer(tb)))
}

score_pair <- function(x) {
  if (!grepl("^[0-9]+-[0-9]+$", x)) stop("Unsupported score")
  as.integer(strsplit(x, "-", fixed = TRUE)[[1]])
}

score_state <- function(sets, games, points, server) {
  if (!server %in% 1:2) stop("Unrecognized server")
  g <- score_pair(games)
  p <- if (all(g == 6)) score_pair(points) else
    match(strsplit(points, "-", fixed = TRUE)[[1]], c("0","15","30","40","AD")) - 1L
  if (length(p) != 2 || anyNA(p)) stop("Unrecognized point score")
  order <- c(server, 3-server)
  c(score_pair(sets)[order], g[order], p[order], server)
}

serve_features <- function(text) {
  # Later fault-location wording is not the attempted serve direction.
  prefix <- "^1st serve( wide| to body| down the T)?(?=[,;])"
  if (any(!grepl(prefix, text, perl = TRUE))) stop("Unrecognized first delivery")
  direction <- sub(paste0(prefix, ".*"), "\\1", text, perl = TRUE)
  direction <- c("WIDE","BODY","T","UNKNOWN")[match(direction, c(" wide"," to body"," down the T",""))]
  first <- sub(" 2nd serve.*", "", text)
  second <- sub("^.* 2nd serve", "", text)
  fault <- grepl(", fault \\(", first)
  has_second <- grepl(" 2nd serve", text, fixed = TRUE)
  positive <- function(x) grepl("\\b(return|ace|service winner)\\b", x)
  df <- grepl("double fault", text, fixed = TRUE)
  if (any(fault != has_second | fault == positive(first) |
          (df & !fault) | (fault & (df == positive(second) | df != grepl(", fault \\(", second))) |
          grepl("replay|overrule|void|penalty", text, ignore.case = TRUE) |
          (grepl("challenge", text) & !grepl("challenge was incorrect", text, fixed = TRUE))))
    stop("Unresolved serve observation")
  data.frame(first_in = !fault, direction, double_fault = df, ace = grepl("\\bace\\b", text))
}

point_table <- function(path) {
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  log <- lines[startsWith(lines, "var pointlog = '")]
  if (length(log) != 1 || !endsWith(trimws(log), "</table>';")) stop("Invalid point log")
  rows <- regmatches(log, gregexpr("<tr>.*?</tr>", log, perl = TRUE))[[1]]
  if (length(rows) < 2 || !identical(public_cell_text(gsub("</th>", " ", rows[1], fixed = TRUE)),
                                    "Server Sets Games Points")) stop("Wrong point header")
  cells <- lapply(rows[-1], function(x) {
    v <- regmatches(x, gregexpr("<td[^>]*>.*?</td>", x, perl = TRUE))[[1]]
    if (length(v) != 5) stop("Wrong row width")
    public_cell_text(gsub("&#8209;", "-", gsub("\\'", "'", v, fixed = TRUE), fixed = TRUE))
  })
  z <- do.call(rbind, cells)
  blank <- rowSums(z != "") == 0
  if (any(!nzchar(z[!blank, ]))) stop("Partial point row")
  data.frame(source_row = which(!blank) + 1L, server_name = z[!blank,1], sets = z[!blank,2],
             games = z[!blank,3], points = z[!blank,4], text = z[!blank,5])
}

replay_chart <- function(cfg, raw, totals) {
  path <- file.path(c4_reference, cfg$html)
  if (sha256_file(path) != cfg$sha256) stop("Chart fingerprint conflict")
  d <- point_table(path)
  d$chart <- cfg$chart
  d$ordinal <- seq_len(nrow(d))
  d$server <- match(d$server_name, c(cfg$player1, cfg$player2))
  states <- Map(score_state, d$sets, d$games, d$points, d$server)
  if (nrow(d) != as.integer(cfg$expected_points) || !all(states[[1]] == c(rep(0,6),1)))
    stop("Unexpected coverage or initial state")
  # Calculate opportunity flags from the two legal branches before looking ahead.
  options <- lapply(states, opportunities)
  flags <- as.data.frame(do.call(rbind, lapply(options, '[[', "flags")))
  flags$union <- as.logical(flags$union); flags$tiebreak <- as.logical(flags$tiebreak)
  d <- cbind(d, flags, serve_features(d$text))
  d$winner <- NA_integer_
  ends <- character()
  d$game <- 1L
  game <- 1L
  for (i in d$ordinal) {
    d$game[i] <- game
    possible <- vapply(options[[i]]$branches, function(b) {
      if (i < nrow(d)) !b$match && all(b$state == states[[i+1]]) else
        b$match && b$state[as.integer(cfg$winner)] == 2 &&
          paste(c(ends,b$end),collapse=" ") == cfg$terminal_score_fixed
    }, logical(1))
    if (sum(possible) != 1) stop("Nonunique or illegal score transition at ", i)
    d$winner[i] <- which(possible)
    branch <- options[[i]]$branches[[d$winner[i]]]
    ends <- c(ends, branch$end)
    if (branch$game) game <- game + 1L
  }
  d$winner_basis <- "INFERRED_FROM_SOURCE_SCORE"
  if (any(d$double_fault & d$winner == d$server) || any(d$ace & d$winner != d$server))
    stop("Serve terminal contradicts point winner")
  if (cfg$chart != "MARSEILLE") {
    x <- raw[raw$chart == cfg$chart, ]
    if (nrow(x) != nrow(d) || !all(x$match_id == cfg$match_id) ||
        !all(x$Pt == d$ordinal & as.integer(sub(" .*","",x[["Gm#"]])) == d$game &
             x$Svr == d$server & x$PtWinner == d$winner & x$Pts == d$points &
             x$first_in == d$first_in & x$direction == d$direction & x$double_fault == d$double_fault))
      stop("Benchmark point disagreement")
    if (!all(do.call(rbind, states)[,1:4] == as.matrix(x[c("Set1","Set2","Gm1","Gm2")])))
      stop("Benchmark game or set disagreement")
  }
  for (j in 1:2) {
    sv <- d$server == j
    win <- d$winner == j
    observed <- c(svpt=sum(sv), "1stIn"=sum(sv & d$first_in),
      "1stWon"=sum(sv & win & d$first_in), "2ndWon"=sum(sv & win & !d$first_in),
      df=sum(sv & d$double_fault))
    x <- totals[totals$chart == cfg$chart & totals$player == j, ]
    if (nrow(x) != 5 || !setequal(names(observed), x$field) ||
        !all(observed[x$field] == x$public_value)) stop("Point log disagrees with chart totals")
  }
  d
}

replay_pinned_charts <- function() {
  # Generated by the original gate. Stop on any change to its conflicts or benchmark.
  annual <- "data/local/c4-source-reconciliation.csv"
  ledger <- "data/local/c4-raw-benchmark-ledger.csv"
  if (sha256_file(annual) != "d5b4aef86c16870970b0085a36540d5f0b7be6e599e0d1a21858b73c8171cfad" ||
      sha256_file(ledger) != "081f5a8ce6143217de618ae3020ba2dfc6060f84369b3fe4123f8392f463cc0c")
    stop("Recheck source reconciliation before proceeding")
  raw <- read_source_csv(ledger)
  totals <- read.csv(annual)
  cfg <- read_source_csv("data/manifests/c4-fixed-chart-inputs.csv")
  do.call(rbind, lapply(seq_len(nrow(cfg)), function(i) replay_chart(cfg[i, ], raw, totals)))
}

groups <- function(d) with(d, list(
  ALL = rep(TRUE,nrow(d)), BP_1 = bp==1, BP_2 = bp==2, SP_1 = sp==1, SP_2 = sp==2,
  MP_1 = mp==1, MP_2 = mp==2, BP_SP = bp>0 & sp>0, BP_MP = bp>0 & mp>0,
  SP_MP = sp>0 & mp>0, BP_SP_MP = bp>0 & sp>0 & mp>0, UNION = union,
  OTHER = !union, TB = tiebreak, TB_UNION = tiebreak & union))

directions <- c("WIDE","BODY","T","UNKNOWN")
rate <- function(w,n) ifelse(n>0,w/n,NA_real_)

describe_points <- function(d, server) {
  chart <- unique(d$chart)
  x <- d[d$server == server, ]
  stopifnot(length(chart)==1, !anyNA(x[c("winner","first_in","direction","bp","sp","mp")]),
            all(x$direction %in% directions))
  g <- groups(x)
  count <- function(test) vapply(g, function(mask) sum(mask & test), integer(1))
  n <- count(TRUE)
  won <- count(x$winner == 1)
  out <- data.frame(chart, server, group=names(g), n, won, rate=rate(won,n),row.names=NULL)
  if (server==1) {
    out$first_in <- count(x$first_in)
    out$first_rate <- rate(out$first_in,n)
    out$first_won <- count(x$first_in & x$winner==1)
    out$second_won <- won - out$first_won
    for (label in directions) {
      mask <- x$direction == label
      k <- count(mask)
      out[[label]] <- k
      out[[paste0(label,"_share")]] <- rate(k,n)
      out[[paste0(label,"_in")]] <- count(mask & x$first_in)
      out[[paste0(label,"_won")]] <- count(mask & x$winner==1)
    }
    stopifnot(all(rowSums(out[directions])==n))
  }
  out
}

# Test each ordinary game in isolation. An unchanged winner and game boundary
# restore both the score and server for every subsequent game.
reduced_game <- function(game, remove) {
  x <- game[!game$ordinal %in% remove, ]
  state <- score_state(game$sets[1],game$games[1],game$points[1],1)
  for (i in seq_len(nrow(x))) {
    o <- opportunities(state)
    b <- o$branches[[x$winner[i]]]
    if (b$game != (i == nrow(x))) return(NULL)
    x[i, c("bp","sp","mp")] <- as.list(o$flags[1:3])
    x$union[i] <- o$flags["union"] == 1
    state <- b$state
  }
  if (!nrow(x) || tail(x$winner,1)!=tail(game$winner,1) ||
      sum(x$bp>0)!=sum(game$bp>0) ||
      sum(x$bp>0 & x$winner==1)!=sum(game$bp>0 & game$winner==1)) return(NULL)
  x
}

segovia_cases <- function(d) {
  s <- d[d$server==1 & !d$tiebreak, ]
  cases <- list()
  for (game in split(s,s$game)) {
    losses <- with(game,ordinal[first_in & winner==2])
    wins <- with(game,ordinal[!first_in & winner==1 & !ace])
    for (loss in losses) for (win in wins) {
      pair <- sort(c(loss,win))
      alt <- reduced_game(game,pair)
      if (is.null(alt)) next
      original <- game[game$ordinal %in% alt$ordinal, ]
      changed <- alt$ordinal[alt$bp!=original$bp | alt$mp!=original$mp | alt$sp!=original$sp]
      loop <- diff(pair)==1 && pair[2]<max(game$ordinal) && d$points[pair[1]]==d$points[pair[2]+1]
      stats <- describe_points(rbind(d[d$game!=game$game[1], ],alt),1)
      cases[[length(cases)+1]] <- data.frame(loss, win, loop,
        flag_changes=paste(changed,collapse=","), stats)
    }
  }
  do.call(rbind,cases)
}

marseille_cases <- function(d) {
  # Moving a first-in to a second delivery leaves every score and winner fixed.
  # Each possible Rublev change has identical Bonzi return results.
  targets <- with(d,ordinal[first_in & winner==1])
  bonzi <- targets[d$server[targets]==1]
  rublev <- targets[d$server[targets]==2]
  pairs <- expand.grid(bonzi=bonzi,rublev=rublev)
  cases <- list()
  for (i in bonzi) {
    alt <- d
    alt$first_in[i] <- FALSE
    for (label in directions) {
      alt$direction[i] <- label
      cases[[length(cases)+1]] <- data.frame(bonzi=i, attempted=label, describe_points(alt,1))
    }
  }
  list(pairs=pairs, cases=do.call(rbind,cases))
}

chart_results <- function(d) {
  seg <- d[d$chart=="SEGOVIA", ]
  mar <- d[d$chart=="MARSEILLE", ]
  both <- function(server) rbind(describe_points(seg,server),describe_points(mar,server))
  scenarios <- marseille_cases(mar)
  list(service=both(1),returns=both(2),segovia=segovia_cases(seg),
       marseille=scenarios$cases,pairs=scenarios$pairs)
}

if (sys.nframe()==0L) {
  args <- commandArgs(trailingOnly=TRUE)
  if (length(args)!=1L) stop("Supply the unchanged original tennis source root")
  audit_point_source_admission(args[1])
  points <- replay_pinned_charts()
  results <- chart_results(points)
  for (item in names(results))
    write.csv(results[[item]],paste0("data/local/bonzi-chart-",item,".csv"),row.names=FALSE)
  write.csv(points,"data/local/bonzi-chart-points.csv",row.names=FALSE)
  cat("Chart-only supplement. C4 remains blocked.\n")
  print(subset(results$service,group %in% c("ALL","UNION","OTHER"),
               select=c(chart,group,n,won,first_in,WIDE,BODY,T,UNKNOWN)),row.names=FALSE)
  print(subset(results$returns,group %in% c("ALL","UNION","OTHER")),row.names=FALSE)
  cat(sum(results$segovia$group=="ALL"),"Segovia pairs and",nrow(results$pairs),"Marseille pairs\n")
}
