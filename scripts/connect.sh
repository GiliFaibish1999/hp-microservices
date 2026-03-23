# wait and check 
kubectl get pods -n student-app

# 4 - access app
minikube ip

# Edit /etc/hosts: <MINIKUBE_IP> student.local

# enter with ingress
# 1 - in different terminal you keep open - run 
sudo minikube tunnel

# back in original terminal
kubectl get svc -n student-app

# see the EXTERNAL-IP of the flask-service
# open browser in http://<EXTERNAL-IP>/