# Kubernetes + Minikube Cleanup Options

This document contains all cleanup methods for the 3-tier ShopApp Kubernetes deployment running on Minikube.

---

# OPTION 1 — Clean Only Your App (Recommended)

Delete the entire `shopapp` namespace.

```bash
kubectl delete namespace shopapp
```

## What gets deleted automatically

* Pods
* Services
* Deployments
* ReplicaSets
* Ingress
* ConfigMaps
* Secrets

## Verify cleanup

```bash
kubectl get all -n shopapp
```

Expected:

```text
No resources found
```

OR:

```text
Error from server (NotFound): namespaces "shopapp" not found
```

---

# Verify Namespace Removal

```bash
kubectl get ns
```

`shopapp` should no longer appear.

---

# OPTION 2 — Delete Using YAML Files

Inside the `shopapp` project folder:

```bash
kubectl delete -f .
```

## What this does

Deletes all resources defined in the YAML manifests.

## Difference vs Namespace Deletion

| Method                             | Behavior                            |
| ---------------------------------- | ----------------------------------- |
| `kubectl delete namespace shopapp` | Deletes everything inside namespace |
| `kubectl delete -f .`              | Deletes only YAML-defined resources |

---

# OPTION 3 — Delete Specific Resources Individually

## Delete Frontend Deployment

```bash
kubectl delete deployment frontend -n shopapp
```

## Delete Backend Deployment

```bash
kubectl delete deployment backend -n shopapp
```

## Delete Database Deployment

```bash
kubectl delete deployment database -n shopapp
```

---

# Delete Services

## Frontend Service

```bash
kubectl delete svc frontend-service -n shopapp
```

## Backend Service

```bash
kubectl delete svc backend-service -n shopapp
```

## Database Service

```bash
kubectl delete svc db-service -n shopapp
```

---

# Delete Ingress

```bash
kubectl delete ingress shopapp-ingress -n shopapp
```

---

# Delete ConfigMap

```bash
kubectl delete configmap shopapp-config -n shopapp
```

---

# Delete Secret

```bash
kubectl delete secret shopapp-secret -n shopapp
```

---

# OPTION 4 — Remove /etc/hosts Entry

You previously added:

```text
192.168.49.2 shopapp.local
```

Edit hosts file:

```bash
sudo nano /etc/hosts
```

Delete this line:

```text
192.168.49.2 shopapp.local
```

Save and exit:

```text
CTRL+O
ENTER
CTRL+X
```

---

# OPTION 5 — Stop Minikube (Keep Cluster State)

Stops Minikube but preserves all cluster data.

```bash
minikube stop
```

## What stops

* Kubernetes API Server
* Pods
* Networking
* Container Runtime
* VM/Container

## What remains

All cluster resources remain saved.

Later you can restart using:

```bash
minikube start
```

---

# OPTION 6 — Full Cluster Reset (Delete Entire Minikube Cluster)

Completely removes the Minikube cluster.

```bash
minikube delete
```

## What gets removed

* All namespaces
* All pods
* All services
* All deployments
* All ingress resources
* All ConfigMaps
* All Secrets
* Volumes
* Images
* Cluster networking
* Cluster state

## Verify deletion

```bash
minikube status
```

Expected:

```text
Profile "minikube" not found
```

---

# Recommended Cleanup Flow

## Fast Resume Later

```bash
minikube stop
```

---

## Remove Only Application

```bash
kubectl delete namespace shopapp
```

---

## Full Fresh Start

```bash
minikube delete
```

---

# Real-World Mapping

| Local Minikube Action | Cloud/Production Equivalent    |
| --------------------- | ------------------------------ |
| Delete namespace      | Remove application environment |
| Minikube stop         | Stop worker nodes              |
| Minikube delete       | Destroy entire cluster         |

---

# Important Kubernetes Learning

Using one namespace per application is a best practice because cleanup becomes very simple:

```bash
kubectl delete namespace myapp
```

This safely removes the complete application stack in one command.
