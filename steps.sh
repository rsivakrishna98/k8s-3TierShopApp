siva@yottta:~$ minikube status
minikube
type: Control Plane
host: Stopped
kubelet: Stopped
apiserver: Stopped
kubeconfig: Stopped

siva@yottta:~$ minikube start
😄  minikube v1.38.1 on Ubuntu 22.04
✨  Using the docker driver based on existing profile
👍  Starting "minikube" primary control-plane node in "minikube" cluster
🚜  Pulling base image v0.0.50 ...
🔄  Restarting existing docker container for "minikube" ...
🐳  Preparing Kubernetes v1.35.1 on Docker 29.2.1 ...
🔎  Verifying Kubernetes components...
    ▪ Using image gcr.io/k8s-minikube/storage-provisioner:v5
🌟  Enabled addons: default-storageclass, storage-provisioner
🏄  Done! kubectl is now configured to use "minikube" cluster and "default" namespace by default
siva@yottta:~$ minikube status
minikube
type: Control Plane
host: Running
kubelet: Running
apiserver: Running
kubeconfig: Configured


1. Enable Ingress on Minikube first
    # Enable nginx ingress controller addon
    minikube addons enable ingress

    # Verify ingress controller is running (takes 1-2 mins)
    kubectl get pods -n ingress-nginx -w

    # Wait until you see:
        ingress-nginx-controller-xxxxx   1/1   Running

2. Now apply everything — one command!
    # Make sure you are inside shopapp folder
    ls
    # Should show: 1-namespace.yaml  2-configmap.yaml  3-secret.yaml
    #              4-frontend-deployment.yaml  5-backend-deployment.yaml
    #              6-database-deployment.yaml  7-services.yaml  8-ingress.yaml

    # Apply entire folder at once
    kubectl apply -f .

3. Watch everything come up
    kubectl get pods -n shopapp -w
        # Wait until ALL pods show 1/1 Running — you should see:
        #     frontend-xxxxx   1/1 Running  (×3)
        #     backend-xxxxx    1/1 Running  (×2)
        #     database-xxxxx   1/1 Running  (×1)
        #     Total = 6 pods across 3 tiers!

4. Access the app — 2 ways on Minikube
    4.1 Way 1 — NodePort (works immediately)
        minikube service frontend-service -n shopapp
            # Opens browser directly at http://MINIKUBE-IP:30090
    4.2 Way 2 — Ingress with domain name
        # Get minikube IP
        minikube ip
        # Example: 192.168.49.2

        # Add to /etc/hosts so shopapp.local resolves to minikube
        echo "$(minikube ip) shopapp.local" | sudo tee -a /etc/hosts

        # Now open browser at:
        # http://shopapp.local        → frontend
        # http://shopapp.local/api    → backend
        # http://shopapp.local/db     → database
    Or curl from terminal:
        curl http://shopapp.local
        curl http://shopapp.local/api
        curl http://shopapp.local/db

5. Full verification after deploy
    # See everything at once
    kubectl get all -n shopapp

    # Check all 3 tiers running
    kubectl get pods -n shopapp -o wide

    # Check services
    kubectl get services -n shopapp

    # Check ingress
    kubectl get ingress -n shopapp

    # Verify frontend env vars
    kubectl exec -it -n shopapp \
    $(kubectl get pod -n shopapp -l app=frontend -o jsonpath='{.items[0].metadata.name}') \
    -- env | grep -E "APP_NAME|APP_ENV|API_URL"

    # Verify backend has secret values
    kubectl exec -it -n shopapp \
    $(kubectl get pod -n shopapp -l app=backend -o jsonpath='{.items[0].metadata.name}') \
    -- env | grep -E "DB_HOST|DB_PASSWORD|API_KEY"

    # Test service DNS from frontend pod
    kubectl exec -it -n shopapp \
    $(kubectl get pod -n shopapp -l app=frontend -o jsonpath='{.items[0].metadata.name}') \
    -- wget -qO- backend-service.shopapp.svc.cluster.local | grep title

6. What you'll prove end to end
    Browser → shopapp.local      → Ingress → frontend-service → 3 frontend pods
    Browser → shopapp.local/api  → Ingress → backend-service  → 2 backend pods
    Frontend pod → curl backend-service (ClusterIP DNS) → backend pods
    Backend pod  → has DB_PASSWORD from Secret injected
    All pods     → have ConfigMap values injected

'##
##### cleanup
    # Delete entire namespace and all resources in it
    kubectl delete namespace shopapp