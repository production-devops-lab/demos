# Error budget: the math from the video

| SLO (30 days) | Budget | Allowed failure in 30 days |
|---|---|---|
| 99%    | 1%     | 432 minutes (7 h 12 min) |
| 99.5%  | 0.5%   | 216 minutes (3 h 36 min) |
| 99.9%  | 0.1%   | 43.2 minutes |
| 99.95% | 0.05%  | 21.6 minutes |
| 99.99% | 0.01%  | 4.3 minutes |

30 days = 30 × 24 × 60 = 43,200 minutes. Allowed failure = 43,200 × (100% − SLO).

Try it yourself in a terminal:

```console
$ awk 'BEGIN { slo = 99.9; print 43200 * (100 - slo) / 100, "minutes" }'
43.2 minutes
```

Exercise: your team agreed on 99.5%. An outage on Tuesday lasted 3 hours. How many minutes are left this
month, and can a risky release go out on Friday? (Answer: 216 − 180 = 36 minutes left; with only 36
minutes, a risky release usually waits.)
