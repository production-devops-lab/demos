#!/usr/bin/env bash
# CKAD lesson 1, challenge. An original practice task, not a real exam question.
# Task: build the lab, save a Pod manifest with a dry run, create the Pod from the file, verify it runs.
set -euo pipefail
kind create cluster --name lab --config kind-lab.yaml      # once: about two minutes
kubectl run web --image=nginx:1.27 --dry-run=client -o yaml > web.yaml
kubectl apply -f web.yaml
kubectl wait --for=condition=Ready pod/web --timeout=120s
kubectl get pod web -o wide
# clean up: kubectl delete -f web.yaml    (and, to remove the lab: kind delete cluster --name lab)
