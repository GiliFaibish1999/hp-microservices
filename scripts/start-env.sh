############################
    # Starting the env #
############################
# 1 - start minikube
minikube stop
minikube start --cni calico
minikube addons enable metrics-server
minikube addons enable ingress
