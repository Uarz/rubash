# Diagnostic driver for rubash#2902 shellquote.t:43 (eval round-trip family),
# run under real modernish (pin 63bdae02) on Linux:
#   MSH_SHELL=<shell> <shell> bin/modernish -c "$(cat ci/sqdiag.sh)"
# Mirrors lib/modernish/tst/shellquote.t TEST block 1 and the CESCQUOT /
# BUG_DOLRCSUB shape; dumps the exact qstring bytes at the first failing level.

use var/shellquote

shellquote_orig_string_1=\'
shellquote_orig_string_2=a\"${CCv}\$d${CCa}ef${CC01}g\`${CCn}ij${CC7F}\\l${CCr}mn
shellquote_orig_string_3=$ASCIICHARS
if utf8Locale; then
	shellquote_orig_string_4=$(printf '\n\n\thi t$here,
	let'\''s check\th\\\303\264w `this` pr\303\263gram
	handles '\''quoting'\'' of \\weird multi#line *strings*.\n\\\\\\\n\t\\ \\  \\  \nX')
	shellquote_orig_string_4=${shellquote_orig_string_4%X}
else
	shellquote_orig_string_4=$CCn$CCn$CCt'hi t$here,
	let'\''s check	h\\\ow `this` program
	handles '\''quoting'\'' of \\weird multi#line *strings*.'$CCn'\\\\\\'$CCn$CCt'\\ \\  \\  '$CCn
fi
shellquote_orig_string_5=a\`$CCa$CCv$CCn

for OPT in '' -f -P -fP; do
	for i in 1 2 3 4 5; do
		eval "ostring=\${shellquote_orig_string_$i}"
		qstring=$ostring
		lvl=0
		qfail=
		while [ $lvl -lt 12 ]; do
			if ! shellquote $OPT qstring; then
				echo "DIAG SQFAIL opt=${OPT:-default} i=$i lvl=$lvl"
				qfail=1
				break
			fi
			lvl=$((lvl+1))
			if ! (PATH=/dev/null; set -e; eval "qstring=$qstring"); then
				echo "DIAG EVALFAIL opt=${OPT:-default} i=$i lvl=$lvl"
				printf '%s' "$qstring" | od -An -c | head -40
				qfail=1
				break
			fi
		done
		[ -n "$qfail" ] || echo "DIAG OK opt=${OPT:-default} i=$i"
	done
done

foo=$(printf '{%s}' $'bar' $$'bar' $$$'bar' $$$$'bar')
echo "DIAG CESCQUOT foo:"
printf '%s' "$foo" | od -An -c | head -5
case $foo in
( {\$bar}{${$}bar}{${$}\$bar}{${$}${$}bar} )
	echo "DIAG CESCQUOT no-bug arm" ;;
( {bar}{${$}bar}{${$}bar}{${$}${$}bar} )
	echo "DIAG CESCQUOT CESCQUOT arm" ;;
( {bar}{bar}{${$}bar}{${$}bar} )
	echo "DIAG CESCQUOT both arm" ;;
( * )
	echo "DIAG CESCQUOT other arm" ;;
esac

case $(IFS=''; PATH=$DEFPATH command echo $$'hi') in
( hi )	echo "DIAG DOLRCSUB bug arm" ;;
( * )	echo "DIAG DOLRCSUB clean arm" ;;
esac

echo "DIAG DONE"
