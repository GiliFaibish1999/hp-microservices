############################
    # Starting the app #
############################

# 1 - build app image
eval $(minikube docker-env)
docker build -t student-flask:latest app/

# in cases where cache makes problems
docker build --no-cache -t student-flask:latest app/

# 2 - apply stable state
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/db/pvc.yaml
kubectl apply -f k8s/flask-deployment.yaml
kubectl apply -f k8s/flask-service.yaml
kubectl apply -f k8s/ingress.yaml
kubectl apply -f k8s/network-policy.yaml
kubectl apply -f k8s/hpa.yaml

# verify 
kubectl get pods -n student-app
kubectl get svc -n student-app