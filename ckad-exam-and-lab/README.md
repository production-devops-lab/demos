# The CKAD Exam Explained (Kubernetes v1.37), Plus a Lab You Can Build Today

![The CKAD Exam Explained (Kubernetes v1.37), Plus a Lab You Can Build Today](img/thumbnail.jpg)

**Video:** https://youtu.be/I6fPl-tnUq8

The CKAD exam (Certified Kubernetes Application Developer) explained simply, from the official CNCF curriculum: 2 hours, performance-based in a real terminal, one retake and two simulator sessions included, based on Kubernetes v1.37. The five domains with their weights, what is new in the curriculum (Helm, Kustomize, CRDs and Operators, authentication and admission), then a free practice lab on your own PC: a three-node kind cluster on the exam's Kubernetes version, plus the two speed tricks you will use in every task: dry-run to YAML and kubectl explain. Check the official exam page before you book: details change.

Part of an independent CKAD course. It is not affiliated with, sponsored by or endorsed by the CNCF or the Linux Foundation.

## Files in this folder

- [`kind-lab.yaml`](kind-lab.yaml)
- [`challenge-solution.sh`](challenge-solution.sh) (solution of the challenge: try it yourself first)

## What you need

A Linux shell (a VM, WSL or a container is fine). Everything runs inside this folder.

The outputs below were captured for real on the lab cluster. On yours, names, ages, IPs and ports will differ; everything else should match.

## The lesson, step by step

The same explanations as the video, with every command and its real output. Read it, then run it yourself.

The CKAD exam, explained, plus a lab you can build today. This is a practice cluster on a normal PC: three nodes, Kubernetes one point thirty-seven.

```console
$ kubectl get nodes
NAME                STATUS   ROLES           AGE   VERSION
lab-control-plane   Ready    control-plane   33d   v1.37.0
lab-worker          Ready    <none>          33d   v1.37.0
lab-worker2         Ready    <none>          33d   v1.37.0
```

One point thirty-seven is exactly the version the CKAD exam is based on. By the end, you will have this cluster too.

### The plan

Today: how the exam works. Time, format, and what is included. The five domains, and what is new in the curriculum. Then your lab: a kind cluster, and two speed tricks for every task.

You will need the basics from Kubernetes from Zero: Pods, Deployments and Services. And Docker: on Linux, or Docker Desktop with WSL two on Windows. Plus kind and kubectl: two small, free tools.

### The exam

The exam lasts two hours, online, with a proctor watching. It is performance based: you solve real tasks in a real terminal. No multiple choice. It is based on Kubernetes one point thirty-seven, and follows new releases within a few weeks. One retake and two simulator sessions are included. Always check the official page before you book.

Five domains. The biggest, twenty-five percent: environment, configuration and security. Twenty percent each: design and build, and deployment. Twenty percent: services and networking. And fifteen percent: observability and maintenance.

The curriculum now includes Helm, to deploy existing packages, and Kustomize. Custom resources and operators: the things that extend Kubernetes. Authentication, authorization and admission. And blue green and canary releases, with plain Kubernetes.

So far: two hours, real tasks, Kubernetes one point thirty-seven. Five domains, and configuration and security weigh the most. Next: the lab you practice on. If this helps, subscribe: one lesson per objective is coming.

### Your lab

```
# A three-node practice cluster: one control plane, two workers
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

kind runs Kubernetes nodes as Docker containers. This small file describes the cluster. One control plane: it runs the API server and the scheduler. And two workers, where your Pods run. Three nodes, like a small real cluster.

```console
$ kind create cluster --name lab --config kind-lab.yaml
```

One command creates it. You run it once: it takes a couple of minutes.

- `kind create cluster`: create a new cluster
kind create cluster makes a new cluster.

- `--name lab`: its name: lab
Dash dash name lab gives it a name.

- `--config kind-lab.yaml`: the three nodes from our file
And dash dash config reads our three nodes from the file.

Our cluster is already created. kind lists it.

```console
$ kind get clusters
lab
```

kubectl version shows the client and the server. Keep them within one minor version of each other.

```console
$ kubectl version
Client Version: v1.37.0
Kustomize Version: v5.8.1
Server Version: v1.37.0
```

### Speed

Two tricks for every task. First: never write YAML from scratch. Let kubectl print it. Second: never guess a field name. kubectl explain shows it.

```console
$ kubectl run web --image=nginx:1.27 --dry-run=client -o yaml
```

Trick one, piece by piece.

- `kubectl run web --image=nginx:1.27`: a Pod called web, from the nginx image
kubectl run web, with the nginx image, describes a Pod.

- `--dry-run=client`: create nothing: just build the object
Dash dash dry run equals client: create nothing, just build the object.

- `-o yaml`: print it as YAML
Dash o yaml prints it: a manifest you can save and edit.

We run trick one.

```console
$ kubectl run web --image=nginx:1.27 --dry-run=client -o yaml
apiVersion: v1
kind: Pod
metadata:
  labels:
    run: web
  name: web
spec:
  containers:
  - image: nginx:1.27
    name: web
    resources: {}
  dnsPolicy: ClusterFirst
  restartPolicy: Always
status: {}
```

Trick two: what does restart policy accept? kubectl explain answers, from the cluster's own API.

```console
$ kubectl explain pod.spec.restartPolicy
KIND:       Pod
VERSION:    v1

FIELD: restartPolicy <string>
ENUM:
    Always
    Never
    OnFailure

DESCRIPTION:
    Restart policy for all containers within the pod. One of Always, OnFailure,
    Never. In some contexts, only a subset of those values may be permitted.
    Default to Always. More info:
    https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#restart-policy
    
    Possible enum values:
     - `"Always"`
     - `"Never"`
     - `"OnFailure"`
```

How to study: one domain at a time, in your lab, against the clock. After every task, verify it yourself. In the exam, no one tells you. And save the simulator sessions for the last two weeks.

Exam tip. Each task names a context and a namespace. Switch to them before anything else. A perfect answer in the wrong namespace scores zero.

### Recap

To recap: two hours, real tasks, Kubernetes one point thirty-seven, five domains. Your lab: kind, three nodes, one command. Challenge: build the lab, save a Pod manifest with a dry run, then create it from the file. Solution in the demo repository.

Your lab is ready. Next: the speed kit you will use in every task. Subscribe, and it finds you.

## All the commands, to copy

Run them from inside this folder, in this order.

```bash
kubectl get nodes
kind create cluster --name lab --config kind-lab.yaml
kind get clusters
kubectl version
kubectl run web --image=nginx:1.27 --dry-run=client -o yaml
kubectl explain pod.spec.restartPolicy
```

## Challenge

Challenge: build the lab, save a Pod manifest with a dry run, then create it from the file. Solution in the demo repository.

When you have tried: [`challenge-solution.sh`](challenge-solution.sh).

---

From the [ProductionDevOps](https://www.youtube.com/@production-devops) channel: real-world DevOps and SRE, explained with real commands.
