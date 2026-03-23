##########################################
    #   adding spells microservice  #   
##########################################

# build image
eval $(minikube docker-env)
docker build -t spells-db:latest wiz-db/

#cache problems
docker build --no-cache -t spells-db:latest wiz-db/

# apply k8s manifests
kubectl apply -f k8s/spells/spells-secret.yaml
kubectl apply -f k8s/spells/spells-configmap.yaml
kubectl apply -f k8s/spells/spells-deployment.yaml
kubectl apply -f k8s/spells/spells-service.yaml
kubectl apply -f k8s/pods-network.yaml

# verify 
kubectl get pods -n student-app
kubectl get svc -n student-app