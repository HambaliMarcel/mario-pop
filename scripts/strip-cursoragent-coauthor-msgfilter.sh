#!/bin/sh
# Strip Cursor Agent co-author trailers from commit messages (stdin -> stdout).
grep -vi 'Co-authored-by:.*cursoragent@cursor.com' | tr -d '\r'
