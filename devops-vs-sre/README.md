# DevOps vs SRE: What's Really the Difference (Real Examples)

![DevOps vs SRE: What's Really the Difference (Real Examples)](img/thumbnail.jpg)

**Video:** coming soon on the [channel](https://www.youtube.com/@production-devops).

DevOps vs SRE, explained with three real situations instead of definitions. DevOps is a way of working that any team can adopt; SRE is a way of running production with numbers: a reliability target (SLO), an error budget that decides when to slow down, and a limit on repetitive manual work (toil). We follow the same Friday release, the same nightly manual restart and the same 3 a.m. alert through both kinds of team, then decode what "DevOps Engineer" and "SRE" job ads really ask for, and the skills both share. The error-budget math is on screen: 99.9% over 30 days leaves 43 minutes.

## Files in this folder

- [`error-budget.md`](error-budget.md)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

## The lesson, step by step

The same explanations as the video, with every command. Read it, then run it yourself.

**DevOps vs SRE, in one picture**

```mermaid
%%{init: {"flowchart": {"wrappingWidth": 420, "nodeSpacing": 40, "rankSpacing": 60}}}%%
flowchart LR
  D["<b>DevOps</b><br/>a way of working<br/>ship small changes, often, safely"] --> P["<b>production</b><br/>the app your users see"]
  S["<b>SRE</b><br/>a way of running production<br/>with a target and a budget"] --> P
  classDef d fill:#0d2a4a,stroke:#58a6ff,color:#ffffff
  classDef s fill:#1f6f43,stroke:#3fb950,color:#ffffff
  classDef p fill:#3a3a3a,stroke:#8b949e,color:#ffffff
  class D d
  class S s
  class P p
```

DevOps vs SRE: what's really the difference? DevOps is a way of working: ship small changes, often, safely. SRE is a way of running production, with numbers: a target, and a budget.

DevOps is a culture and a set of practices. Any team can adopt it. SRE is a job, with a contract: reliability that you can measure. They use the same tools. The difference is the question they ask. Three real situations show it.

- `SLO — A reliability target, like 99.9% of requests succeed in 30 days (like a train company promising 99 trains out of 100 on time)`: 
First, two words. An SLO is a reliability target, measured over time. For example: ninety-nine point nine percent of requests succeed in thirty days.

- `Error budget — The failure the SLO still allows: 100% minus the target (like a phone plan's data: spend it on risk, and when it's gone, slow down)`: 
The error budget is the failure the target still allows: a hundred percent minus the target. When it is gone, you slow down.

### Situation 1

Friday, four p.m., a big release is ready. A DevOps team asks: is the pipeline green? Ship it. An SRE team asks one more question: how much error budget is left this month?

Thirty days are forty-three thousand two hundred minutes. With a target of ninety-nine point nine percent, the budget is zero point one percent: forty-three minutes. If an outage already used thirty-eight, only five are left. The big release waits until Monday. That is not a feeling. It is a rule that developers and SREs agreed on in advance.

### Situation 2

Situation two. Every night, someone restarts acme app by hand. The DevOps answer: automate it. The SRE answer goes further: this is toil, and toil has a limit.

- `Toil — Manual, repetitive work that grows with the system and adds nothing lasting (like bailing water from a boat instead of fixing the hole)`: 
Toil is manual, repetitive work. It grows with the system, and leaves nothing lasting behind. Like bailing water instead of fixing the hole.

SRE teams measure it: how many hours a week go to toil? Many teams cap it, often around half of their time. Over the cap, engineering work wins: find why acme app needs the restart, and fix it.

### Situation 3

Situation three: an alert at three a.m. In many DevOps teams, the developers who built it are on call. With SRE, the SREs hold the pager, but only for services that meet a quality bar. If a service pages too often, the pager can go back to its developers until it is fixed. Both write a blameless review the next day: what failed, not who.

### Job ads

Job ads. A DevOps engineer ad usually means pipelines, infrastructure as code, cloud and containers. An SRE ad means on call, SLOs, monitoring, incidents, and writing code that removes toil. And platform engineer: building the internal platform that other teams use. Titles blur from company to company. Read the list of tasks, not the title.

Both roles stand on the same foundation. Linux and networking, where every problem ends up. Scripting and automation: Bash and Ansible. Containers and Kubernetes. And monitoring: metrics, logs and alerts. This channel has a course for each.

In production, the version I see most often: in a small company, one person does both. In a large company, separate teams, joined by a shared target. And the skill that moves you from DevOps to SRE is measuring: turning it feels slow into a number.

### Recap

To recap. DevOps is how we ship. SRE is how reliable, in numbers. The target and the error budget decide when to slow down. Toil gets measured, and capped.

Two names, one production. Next: how to become an SRE, and the skills that actually matter. Subscribe, and it finds you.

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
