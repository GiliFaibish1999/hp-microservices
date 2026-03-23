#################################################
    # updating the flask app (code changes) #
#################################################

# Re-build and restsrt deployment
eval $(minikube docker-env)
docker build -t student-flask:latest app/
kubectl rollout restart deploy/flask-app -n student-app

# in cases where cache makes problems
docker build --no-cache -t student-flask:latest app/
