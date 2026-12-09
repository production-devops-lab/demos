# How to Become an SRE: The Skills That Actually Matter

![How to Become an SRE: The Skills That Actually Matter](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

How to become an SRE (Site Reliability Engineer), without the buzzwords: the three layers of skills that actually matter, in the order to learn them. The foundation (Linux, networking, one scripting language), the platform (containers, Kubernetes, automation, CI/CD), and what makes the job SRE: measuring reliability, observing, responding to incidents and removing toil. On screen, the core SRE move in one line: awk turns a fictional acme-app access log into a reliability number (99.62%). Then three portfolio projects that prove the skills, what SRE interviews really test, and the usual paths into the role.

## Files in this folder

- [`make-log.py`](make-log.py)
- [`sli.sh`](sli.sh)
- [`access.log`](access.log)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## Before you start

The video runs these commands first, off screen:

```bash
python3 make-log.py
```

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

How to become an SRE: the skills that actually matter. This one line reads a web server log, and prints a number.

```console
$ bash sli.sh access.log
```

Ninety-nine point six two percent. Turning it feels slow into a number: that is the core of the job. Here is the path to it.

### The plan

Today: the three layers of skills, in the order to learn them. That script, explained line by line. Then how to prove it: projects, interviews, and the usual ways in.

You will need nothing to install. Just watch. To try the script yourself: any Linux terminal, and the files from the demo repository.

**Three layers, bottom to top**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 420, "rankSpacing": 50}}}%%
flowchart BT
  F["<b>1 · Foundation</b><br/>Linux · networking · scripting"] --> P["<b>2 · Platform</b><br/>containers · Kubernetes · automation · CI/CD"]
  P --> S["<b>3 · SRE</b><br/>measure · observe · respond · remove toil"]
  classDef a fill:#3a3a3a,stroke:#8b949e,color:#ffffff
  classDef b fill:#0d2a4a,stroke:#58a6ff,color:#ffffff
  classDef c fill:#1f6f43,stroke:#3fb950,color:#ffffff
  class F a
  class P b
  class S c
```

Three layers, bottom to top. The foundation, then the platform, then what makes the job SRE. Skip a layer, and the one above it wobbles.

### Layer 1

Layer one, the foundation. Linux: processes, files, permissions, services and logs. Networking: DNS, TCP, HTTP and TLS. Most outages cross the network somewhere. And one scripting language, done well: Bash first, then Python or Go.

### Layer 2

Layer two, the platform. Containers and Kubernetes. Automation: Ansible and infrastructure as code. And CI CD: how a change travels to production.

### Layer 3

Layer three is what makes it SRE. Measure: indicators, targets, error budgets. Observe: metrics, logs and traces, and alerts that only fire when users are hurt. Respond: on call, incidents, and blameless reviews. And remove toil: write code that deletes manual work.

### The SRE move

```
#!/usr/bin/env bash
# The share of requests answered without a server error (status below 500)
awk '{ total++; if ($9 < 500) good++ } END { printf "%.2f%%\n", good * 100 / total }' "$1"
```

Back to the start. A tiny Bash script, and a comment that says what it measures. One awk line does all the work. Next, we take it apart.

```console
$ awk '{ total++; if ($9 < 500) good++ } END { printf "%.2f%%\n", good * 100 / total }' "$1"
```

awk reads the file one line at a time, and runs this program on each line.

- `total++`: count every line = every request
total plus plus counts every line, so every request.

- `if ($9 < 500) good++`: $9 = field 9, the status code · < here means less than
Dollar nine is field nine, the status code. Inside awk, the less than sign compares: it is not a redirection.

- `END { printf "%.2f%%\n", good * 100 / total }`: after the last line: print good ÷ total, 2 decimals
END runs after the last line: it prints good divided by total, with two decimals.

- `"$1"`: the first argument: the log file we pass in
And dollar one is the first argument: the log file we pass in.

A line of the log: who asked, when, what, and the status code, two hundred.

```console
$ head -2 access.log
```

Which requests failed? grep finds the lines where the status starts with a five.

```console
$ grep 'HTTP/1.1" 5' access.log
```

Three errors out of eight hundred: that is the ninety-nine point six two. This is a service level indicator: a measure your users feel.

So far: foundation, platform, then SRE, in that order. And the SRE move: from a feeling to a number. Next: how to prove you can do it. If this helps, subscribe: the courses for each layer are on this channel.

### Prove it

Three projects prove more than a list of tools. First: a small service with a target, and an alert on it. Second: break it on purpose in a lab, then write the runbook and the blameless review. Third: automate one boring manual task, and show the time it saves. Put all three in a public repository, with a short readme.

Interviews test reasoning, not memory. The site is slow: where do you look first, and why? What happens when you type a web address: from DNS, to TLS, to HTTP. Design an alert for this service: what would users notice? And tell me about an incident: a timeline, and what changed after.

The usual ways in. From sysadmin: add code, and measuring. From developer: add Linux, networking and on call. From DevOps: add targets and incident work. In production, the fastest learners I have seen explain any failure with a number and a timeline.

### Recap

To recap: three layers. Foundation, platform, SRE. The core move: measure what users feel. And prove it with projects, not with a list of tools.

Measure what users feel, and the rest follows. Next: the SRE interview classic, the site is slow, debugged step by step. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order (some are expected to fail: that is the point of the demo).

```bash
bash sli.sh access.log
awk '{ total++; if ($9 < 500) good++ } END { printf "%.2f%%\n", good * 100 / total }' "$1"
head -2 access.log
grep 'HTTP/1.1" 5' access.log
```

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
