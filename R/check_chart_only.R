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
