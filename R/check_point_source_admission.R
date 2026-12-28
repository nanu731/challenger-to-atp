source("R/audit_point_source_admission.R")
fails <- function(expr, pattern) {
  message <- tryCatch({force(expr); "NO ERROR"}, error=conditionMessage)
  stopifnot(grepl(pattern,message,fixed=TRUE))
}
stopifnot(source_reconciliation_gate(c(117,67),c(115,66))=="BLOCKED_SOURCE_RECONCILIATION",
 source_reconciliation_gate(c(81,49,36,14),c(81,48,35,15))=="BLOCKED_SOURCE_RECONCILIATION",
 source_reconciliation_gate(c(10,6),c(10,6))=="PASS_NECESSARY_RECONCILIATION_ONLY",
 source_reconciliation_gate(c(NA,6),c(NA,6))=="BLOCKED_REQUIRED_SOURCE_FIELDS",
 source_reconciliation_gate(c(1,-1),c(1,-1))=="BLOCKED_REQUIRED_SOURCE_FIELDS",
 source_reconciliation_gate(numeric(),numeric())=="BLOCKED_REQUIRED_SOURCE_FIELDS",
 source_reconciliation_gate(c(1,2),1)=="BLOCKED_REQUIRED_SOURCE_FIELDS")
# Equal total exposure cannot override first-/second-serve field disagreements.
stopifnot(sum(c(81,97))==178, source_reconciliation_gate(c(81,49,36,14,97,70),c(81,48,35,15,97,69))=="BLOCKED_SOURCE_RECONCILIATION")
cat("PASS exact source refusal, same-total/different-field refusal, missing-not-zero and necessary-only pass state\n")
for(x in list(character(),NA_character_,"-1","1.5","60%","unknown")) fails(public_integer(x),"Missing/noninteger")
stopifnot(identical(public_integer(c("0 (0%)","49","36 (73%)")),c(0L,49L,36L)))
stopifnot(raw_resolving_serve("6w","4b2n#")[["direction"]]=="T",
 raw_resolving_serve("6w","4b2n#")[["first_in"]]=="FALSE",
 raw_resolving_serve("c6+s2v18*","")[["direction"]]=="T",
 raw_resolving_serve("cc5b2n#","")[["direction"]]=="BODY",
 raw_resolving_serve("0e","6f2#")[["direction"]]=="UNKNOWN",
 raw_resolving_serve("0e","6f2#")[["first_in"]]=="FALSE",
 raw_resolving_serve("0*","")[["first_in"]]=="TRUE",
 raw_resolving_serve("4+q2z18w#","")[["first_in"]]=="TRUE",
 raw_resolving_serve("5n","6d")[["double_fault"]]=="TRUE",
 is.na(raw_resolving_serve("4","")[["first_in"]]),is.na(raw_resolving_serve("R","")[["first_in"]]))
cat("PASS public integer counts only; raw resolving lets, T versus wide fault, unknown placement with known status, double faults and unsupported forms\n")
fixture <- tempfile("c4-admission-fixture-",tmpdir="/private/tmp");dir.create(fixture)
path <- file.path(fixture,"counts.html")
row <- function(label,points,won) c(label,points,won,rep("0",7))
basics <- rbind(row("BB Total","10","7 (70%)"),row("BB 1st","6","5 (83%)"),row("BB 2nd","4","2 (50%)"),
 row("XX Total","12","6 (50%)"),row("XX 1st","8","4 (50%)"),row("XX 2nd","4","2 (50%)"))
court <- function(points,won,first,df) rbind(c("Deuce Court",points[1],won[1],rep("0",4),first[1],df[1]),c("Ad Court",points[2],won[2],rep("0",4),first[2],df[2]))
one <- court(c("6","4"),c("4","3"),c("4","2"),c("1","0"));two <- court(c("6","6"),c("3","3"),c("4","4"),c("0","1"))
html <- function(x) { headers <- if(ncol(x)==10L)c('SERVE BASICS','Pts','Won---%',rep('other',7)) else c('BREAKDOWN','Total: Pts','Won---%',rep('other',4),'1stIn','DF'); paste0('<table><tr>',paste0('<th>',headers,'</th>',collapse=''),'</tr>',paste(apply(x,1,function(r)paste0('<tr>',paste0('<td>',r,'</td>',collapse=''),'</tr>')),collapse=''),'</table>') }
write_fixture <- function(b=basics) writeLines(c(paste0("var serve = '",html(b),'<table><tr><td>unrelated later table</td></tr></table>',"';"),
 paste0("var serve1 = '",html(one),"';"),paste0("var serve2 = '",html(two),"';"),'throw new Error("never executed");'),path)
write_fixture();p <- public_serve_counts(path,c("BB","XX"))
stopifnot(identical(p$public_value,c(10L,6L,5L,2L,1L,12L,8L,4L,2L,1L)))
bad <- basics;bad[1,1] <- "BB 1st";write_fixture(bad);fails(public_serve_counts(path,c("BB","XX")),"row labels")
bad <- basics;bad[1,2] <- "11";write_fixture(bad);fails(public_serve_counts(path,c("BB","XX")),"disagree internally")
fails(public_aggregate_table(path,"pointlog",5),"Only fixed")
cat("PASS fixed first-table schema, exact count/court reconciliation, duplicate-label and inconsistent-total refusal; JavaScript stays inert\n")
cat("Fixtures preserved:",fixture,"\n")
