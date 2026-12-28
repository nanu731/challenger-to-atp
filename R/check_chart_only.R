source("R/bonzi_chart_only.R")
flags <- function(s) opportunities(s)$flags
fails <- function(x) inherits(try(force(x), silent=TRUE), "try-error")
stopifnot(
  all(flags(c(0,0,0,0,3,3,1)) == 0),
  all(flags(c(1,1,4,5,2,3,1)) == c(2,2,2,1,0)),
  all(flags(c(0,0,5,4,3,0,1)) == c(0,1,0,1,0)),
  all(flags(c(1,1,6,6,10,10,2)) == c(0,0,0,0,1)),
  all(flags(c(1,1,6,6,10,11,1)) == c(0,2,2,1,1)),
  all(advance(c(0,0,6,6,0,0,1),1)$state == c(0,0,6,6,1,0,2)),
  all(advance(c(0,0,6,6,11,10,1),1)$state == c(1,0,0,0,0,0,1)),
  all(advance(c(0,0,5,6,3,2,1),1)$state == c(0,0,6,6,0,0,2)),
  all(advance(c(0,1,1,4,4,3,1),2)$state == c(0,1,1,4,3,3,1)),
  all(score_state("0-1","5-3","AD-40",2) == c(1,0,3,5,3,4,2)),
  fails(score_state("0-0","0-0","30-35",1)),
  fails(serve_features("1st serve wide;")),
  fails(serve_features("1st serve wide, fault (net).")),
  fails(serve_features("2nd serve down the T, ace.")),
  fails(serve_features("1st serve wide; return, replay.")),
  serve_features("1st serve, ace.")$direction == "UNKNOWN",
  serve_features("1st serve down the T, fault (wide). 2nd serve wide, ace.")$direction == "T"
)
cat("PASS hypothetical pressure flags, overlapping opportunities, tiebreak rotation, deuce and serve guards\n")

# Run these comparisons only after the score fixtures above have passed.
if ("--replay" %in% commandArgs(trailingOnly=TRUE)) {
  points <- replay_pinned_charts()
  results <- chart_results(points)
  s <- results$service
  r <- results$returns
  u <- subset(results$segovia,group=="UNION")
  m <- subset(results$marseille,group=="UNION")
  stopifnot(nrow(points)==556, !anyDuplicated(points[c("chart","ordinal")]),
    all(is.na(s$rate)==(s$n==0)), all(is.na(r$rate)==(r$n==0)),
    all(is.na(s$first_rate)==(s$n==0)), all(is.na(s$UNKNOWN_share)==(s$n==0)),
    all(s$won[s$group=="UNION"]==c(15,4)), all(s$n[s$group=="UNION"]==c(16,8)),
    all(r$won[r$group=="UNION"]==c(4,3)), all(r$n[r$group=="UNION"]==c(12,9)),
    all(s$BODY[s$group=="ALL"]==c(18,3)), all(s$UNKNOWN==0),
    nrow(u)==5, sum(u$loop)==1, u$loss[u$loop]==134, u$win[u$loop]==135,
    sum(u$flag_changes!="")==1, u$flag_changes[u$loss==37]=="36",
    all(u$won==15 & u$n==16), all(range(u$first_in)==c(9,10)),
    nrow(results$pairs)==648, !anyDuplicated(results$pairs),
    nrow(m)==144, all(m$won==4 & m$n==8), all(range(m$first_in)==c(3,4)),
    all(range(m$BODY)==c(0,1)), all(range(m$UNKNOWN)==c(0,1)))
  cat("PASS chart-only replay, denominators, overlap, placement and sensitivity\n")
}
