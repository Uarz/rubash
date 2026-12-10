#!/bin/sh
# rubash#4509 probes: LITERAL bracket patterns mixing `\"` with `\\`.
# Every expectation below is GNU bash 5.3.20's verdict.
v='\'
v=$v"'"
printf 'word: '; printf %s "$v" | od -An -c

check() { # check LABEL WORD MATCH(yes|no) EXPECTED(yes|no)
  if [ "$3" = "$4" ]; then s=OK; else s=FAIL; fi
  printf '%s %-28s want=%-3s got=%s\n' "$s" "$1" "$4" "$3"
}
m() { case $1 in "$2") echo yes ;; *) echo no ;; esac; }

r=$(case $v in ( \\[!0123456789] ) echo yes ;; ( * ) echo no ;; esac)
check 'dbl-esc-arm' "$v" "$r" yes

r=$(case $v in ( *[\"\$\`\\]* ) echo yes ;; ( * ) echo no ;; esac)
check 'both-algos-dq-dollar-tick-bs' "$v" "$r" yes

r=$(case x in ( *[\"\$\`\\]* ) echo yes ;; ( * ) echo no ;; esac)
check 'x-vs-both-algos' 'x' "$r" no

r=$(case $v in ( *[\\]* ) echo yes ;; ( * ) echo no ;; esac)
check 'bracket-bs-only(star)' "$v" "$r" yes

r=$(case '\' in ( [\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'lone-bs-in-bracket' '\' "$r" yes

r=$(case '\' in ( [a\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'bs-set' '\' "$r" yes

r=$(case ']' in ( [\]] ) echo yes ;; ( * ) echo no ;; esac)
check 'escaped-close' ']' "$r" yes

r=$(case '\' in ( [\"\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dq+bs' '\' "$r" yes

r=$(case '\' in ( [\"a\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dq+a+bs' '\' "$r" yes

r=$(case '\' in ( [\"\\a] ) echo yes ;; ( * ) echo no ;; esac)
check 'dq+bs+a' '\' "$r" yes

r=$(case '\' in ( [a\"\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'a+dq+bs' '\' "$r" yes

r=$(case '\' in ( [\\\"a] ) echo yes ;; ( * ) echo no ;; esac)
check 'bs-first' '\' "$r" yes

r=$(case '\' in ( [\"\\\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dq+4bs' '\' "$r" yes

r=$(case '\' in ( [\$\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dollar+bs' '\' "$r" yes

r=$(case '\' in ( [\`\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'tick+bs' '\' "$r" yes

r=$(case '\' in ( [\$\`\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dollar+tick+bs' '\' "$r" yes

r=$(case '"' in ( [\"\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dq-bracket-matches-dq' '"' "$r" yes

r=$(case "'" in ( [\"\\] ) echo yes ;; ( * ) echo no ;; esac)
check 'dq-bracket-rejects-sq' "'" "$r" no
