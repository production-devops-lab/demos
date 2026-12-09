#!/usr/bin/env bash
# The share of requests answered without a server error (status below 500)
awk '{ total++; if ($9 < 500) good++ } END { printf "%.2f%%\n", good * 100 / total }' "$1"
