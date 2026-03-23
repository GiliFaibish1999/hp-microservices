#################################################
    # updating the mysql app (code changes) #
#################################################
eval $(minikube docker-env)
docker build -t spells-db:latest wiz-db/
kubectl rollout restart deploy/spells-db -n student-app

# cache problems case
docker build --no-cache -t spells-db:latest wiz-db/
