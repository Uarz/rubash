#!/usr/bin/env python3
"""Instrument modernish shellquote for forks diagnosis (run inside modernish/).

1. lib/modernish/tst/shellquote.t: before the :43 dquoted eval, print
   i/lvl/len and a B/Q/(?) encoding of qstring ('\\'->B, "'"->Q) to stderr.
2. lib/modernish/mdl/var/shellquote.mm: print which quoting branch each
   shellquote() call takes, plus the value length, to stderr.

Output must go to stderr: modernish's safe.mm/g capture shellquote stdout
inside an eval command substitution, so stdout markers execute as commands.
Pure diagnostics; asserts on every anchor so a pin bump fails loud.
"""
import sys

TST = 'lib/modernish/tst/shellquote.t'
MM = 'lib/modernish/mdl/var/shellquote.mm'


def patch(path, pairs):
    s = open(path).read()
    for old, new in pairs:
        assert old in s, '%s: anchor not found: %r' % (path, old[:60])
        s = s.replace(old, new, 1)
    open(path, 'w').write(s)


tst_pairs = [
    (
        '\t\t\t\tif not (PATH=/dev/null; set -e; eval "qstring=$qstring"); then',
        '\t\t\t\t_enc=; _s=$qstring; while [ -n "$_s" ]; do _c=${_s%"${_s#?}"}; _s=${_s#?}; '
        "if [ \"$_c\" = '\\' ]; then _enc=${_enc}B; elif [ \"$_c\" = \"'\" ]; then _enc=${_enc}Q; "
        'else _enc=${_enc}?; fi; done; '
        "printf 'DQDIAG i=%s lvl=%s opt=%s len=%s enc=%s\\n' \"$i\" \"$lvl\" \"${2-}\" \"${#qstring}\" \"$_enc\" >&2\n"
        '\t\t\t\tif not (PATH=/dev/null; set -e; eval "qstring=$qstring"); then',
    ),
]

mm_pairs = [
    # per-call entry
    (
        '\t\t_Msh_qV_ERR=0\n',
        "\t\t_Msh_qV_ERR=0\n\t\tprintf 'QB call len=%s\\n' \"${#_Msh_qV_VAL}\" >&2\n",
    ),
    # bracket-list shortcut
    (
        "\t\t( '[' | ']' | '[[' | ']]' | '{' | '}' | '{}' )\n",
        "\t\t( '[' | ']' | '[[' | ']]' | '{' | '}' | '{}' )\n\t\t\tprintf 'QB brackets\\n' >&2\n",
    ),
    # single-char backslash-escape
    (
        '\t\t( [!$CONTROLCHARS$SHELLSAFECHARS] )\n',
        "\t\t( [!$CONTROLCHARS$SHELLSAFECHARS] )\n\t\t\tprintf 'QB simple-esc\\n' >&2\n",
    ),
    # single escaped-non-safe char
    (
        '\t\t( \\\\[!$CONTROLCHARS$SHELLSAFECHARS] )\n',
        "\t\t( \\\\[!$CONTROLCHARS$SHELLSAFECHARS] )\n\t\t\tprintf 'QB dbl-esc\\n' >&2\n",
    ),
    # needs quoting (outer case; anchor via its comment, do1fld has a
    # same-shaped arm earlier in the file)
    (
        '\t\t( *[!$SHELLSAFECHARS]* )\n\t\t\t# Contains non-shell-safe characters, or -f is given: quote it.\n',
        '\t\t( *[!$SHELLSAFECHARS]* )\n\t\t\t# Contains non-shell-safe characters, or -f is given: quote it.\n'
        "\t\t\tprintf 'QB needs-quote len=%s\\n' \"${#_Msh_qV_VAL}\" >&2\n",
    ),
    # control chars -> dblQuote
    (
        '\t\t\t( ,*[$CONTROLCHARS]* )\n',
        "\t\t\t( ,*[$CONTROLCHARS]* )\n\t\t\t\tprintf 'QB dblQuote-ctrl\\n' >&2\n",
    ),
    # contains single quote
    (
        "\t\t\t( *\\'* )\n",
        "\t\t\t( *\\'* )\n\t\t\t\tprintf 'QB has-squote\\n' >&2\n",
    ),
    # both algorithms
    (
        '\t\t\t\t( *[\\"\\$\\`\\\\]* )\n',
        "\t\t\t\t( *[\\\"\\$\\`\\\\]* )\n\t\t\t\t\tprintf 'QB both-algos\\n' >&2\n",
    ),
    # naive double-wrap fallback
    (
        '\t\t\t\t( * )\t# The string is safe for simple double-quoting.\n',
        "\t\t\t\t( * )\t# The string is safe for simple double-quoting.\n\t\t\t\t\tprintf 'QB simple-dquote\\n' >&2\n",
    ),
    # simple single-quote fallback
    (
        '\t\t( * )\t# The string is safe for simple single-quoting.\n',
        "\t\t( * )\t# The string is safe for simple single-quoting.\n\t\t\tprintf 'QB simple-squote\\n' >&2\n",
    ),
]

patch(TST, tst_pairs)
patch(MM, mm_pairs)
print('patched', TST, MM)
sys.exit(0)