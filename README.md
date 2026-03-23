# **☸️🐳 Kubernetes hosted Multi Microservice app 🐳☸️**
A cloud-native microservices application deployed on Kubernetes (Minikube),
<br />demonstrating real-world system design: <br /> 
secure service-to-service communication,persistent and external data management,<br />  user authentication with session handling, network isolation, and autoscaling - <br /> all in a fully working web platform.

## **💎 Overview 💎**
This project is a full-stack microservice system composed of:

* **Flask web service –** handles UI, authentication, and business logic
* **SQLite (PVC) –** persistent storage for dynamic user data
* **MySQL service –** external microservice for domain data (spells)

This system hosts a [Harry Potter themed website](#website), using [2 databases](#databases-and-database-actions-in-this-project).

## **🎯 Purpose 🎯**
* Demonstrate Kubernetes architecture
* Show how multiple services interact in a microservice ecosystem
* Implement stateful + stateless components together
* Apply security, scaling, and networking best practices

## **🔷 What this project demonstrates technically in kubernetes 🔷**
1) [Kubernetes systems and Minikube](#kubernetes-systems-and-minikube)

2) [Kubernetes logical isolation - Namespace](#kubernetes-logical-isolation---namespace)

3) [Dynamic PV by PVC](#dynamic-pv-by-pvc)

4) [Secret management](#kubernetes-secrets--configuration-management)

5) [K8S Deployments](#kubernetes-deployments)

6) [Services](#services)

7) [Ingress routing](#ingress-routing)

8) [Network isolation](#network-isolation)

9) [Autoscaling HPA](#autoscaling-hpa)

## **System Design Highlights**
```mermaid
flowchart LR;

%% External
User[User Browser] -->|HTTP student.local| Ingress[Ingress NGINX]

%% Ingress to Service
Ingress --> FlaskService[Flask Service LoadBalancer]

%% Service to Pods (load balancing)
FlaskService --> FlaskPod1[Flask Pod]
FlaskService --> FlaskPod2[Flask Pod]

%% Flask internal logic
FlaskPod1 -->|Read/Write| SQLite[(SQLite DB - PVC)]
FlaskPod2 -->|Read/Write| SQLite

FlaskPod1 -->|Query via DNS| SpellsService[Spells Service NodePort]
FlaskPod2 -->|Query via DNS| SpellsService

%% MySQL backend
SpellsService --> MySQL[(MySQL Pod - Spells DB)]

%% Secrets
Secrets[(K8s Secrets)] --> FlaskPod1
Secrets --> FlaskPod2
Secrets --> MySQL

%% Styling groups
subgraph Kubernetes Cluster - Minikube
    Ingress
    FlaskService

    subgraph Flask Deployment
        FlaskPod1
        FlaskPod2
    end

    SQLite

    SpellsService
    MySQL
    Secrets
end
```
### Microservices separation
* Independent services communicate via Kubernetes Services
### Dual database architecture
* SQLite → dynamic user data (persistent volume)
* MySQL → external static data service
### Authentication & Sessions
* Login validates credentials from DB
* Server-side session maintains user state
* Session used for filtering and authorization
### Secure configuration
* Credentials stored in Kubernetes Secrets
* Injected via environment variables
### Controlled communication
* Ingress → external access
* NetworkPolicies → restrict internal traffic
### Scalability & resilience
* Deployments → self-healing pods
* HPA → automatic scaling based on CPU

## Kubernetes systems and Minikube
*first, let's start with some definitions :* <br /><br />
**Kubernetes in a nutshell -** Kubernetes is a software system for automating the deployment and management of complex, large-scale application systems composed of computer processes running in containers. <br /><br />
**Kubernetes cluster -** A Kubernetes cluster is a group of nodes (physical servers or virtual machines) that provide a way to run, manage and orchestrate containerized applications and services at scale. <br /><br />
**Node -** A node is a single machine (virtual or physical) in the Kubernetes cluster.<br /> It runs the actual pods (which contain your app containers).<br /><br />
**Master Node (Control Plane) -** Node : The brain — decides what runs where - gives instructions. <br /><br />
**Worker Node -** The muscle — follow the instructions and runs your applications (pods). <br /><br />
**ETCD -** a key value store that stores the cluster’s configuration data.. <br /><br />
**Pods -** Pods are the smallest deployable units of Kubernetes. <br />
In its most basic definition, a Pod is a single running instance of a process in a cluster, possibly compromising many containers managed as a single unit by Kubernetes. <br /><br />
**Minikube -**  Minikube is a lightweight Kubernetes implementation that creates a VM on your local machine and deploys a simple cluster containing only one node that acts as both master (control plane) and workers.<br />
<img src="./docs/pics/minikube-dia.png" alt="mk" style="width:490px;height:230px;"/>
<br />

*Relevance here :* <br />
This project hosts an application system with 2 containerized microservices on a Minikube cluster.

## Kubernetes logical isolation - Namespace
*first, let's start with some definitions :* <br /><br />
**Kubernetes Namespaces -** a Kubernetes cluster is a collection of resources, while a Kubernetes namespace is a way to organize those resources within the cluster. <br />
Namespaces provide logical isolation and allow different teams or projects to use the same cluster without interfering with each other. <br />
Each namespace has its own set of resources, such as pods, services, and replication controllers, isolated from other namespaces.  <br />This allows different teams or projects to run their workloads in a shared Kubernetes cluster without interfering with each other.  <br /> <br />
<img src="./docs/pics/namespaces.jpg" alt="ns"/>


*Relevance here :* <br />
My system is isolated by the **[namespace student-app](./k8s/namespace.yaml)**, it is the first object I created and referenced in the rest.<br />
After I apply :
```
kubectl apply -f k8s/namespace.yaml
```
the namespace is added to my cluster
```
❯ kubectl get namespaces               
NAME                   STATUS   
default                Active   
student-app            Active   
```

## Dynamic PV by PVC
*first, let's start with some definitions :* <br /><br />
**Stateful applications -** Applications that retain data across sessions. <br />
In other words, when the application restarts after having shut down, <br />
the new application session needs to be able to access data generated by the previous one. <br /><br />
**Volume -**  both Pods and Servers need resources to run, including memory/CPU, and also hard drives. <br />
For servers, this is disk space, while for containers, it's volumes. A volume is a directory that Pod containers can access and use to store data. <br /><br />
**Persistent Volume (PV) -** is a portion of data storage partitions allocated on a given storage system. <br />
PVs are resources of the K8S Cluster, just as nodes are resources of the cluster. <br />
PVs are used like Volume Plugins, but their lifecycle is independent of the Pod using the PV - meaning the Pod may be deleted, but the PV will continue to exist.<br /><br />
**PersistentVolumeClaim (PVC) -** A PVC is a request for the allocation of a storage partition by a user. <br />
A PVC uses PV resources much like a Pod uses Node resources. <br />
A Pod can request specific resources (CPU/Memory) that the Node needs to allocate to it. <br />
Similarly, a PVC will request a storage partition with a specific capacity and access mode (e.g., ReadWriteOnce or ReadWriteMany...).<br /><br />
**Dynamic PV -** When no static PVs satisfy the PVC's conditions, the Cluster will attempt to create PVs according to the PVC's requirements. <br /><br />
**ReadWriteOnce (RWO) -** type of access mode, A volume can be mounted by a node. <br />
This volume can then be accessed by multiple Pods, provided that these Pods are running on the same node. <br /><br />
**HostPath Volume -**  A hostPath volume mounts a file or directory from the host node’s file system directly to the pod. <br /> This volume type makes data accessible to pods even if they restart, as long as it remains on the same node. <br /> It allows the data to persist on the node even if the container or pod is deleted. <br />
hostPath volumes are tied to the local node’s filesystem - not recommended for multi-node clusters. <br />

*Relevance here :* <br />
My flask app is a stateful application, thus, it uses a PV for users DB. <br />
Users DB uses persistent storage, meaning - Pod deletion ≠ data loss. <br />
This PV is dynamically created and mounted according to the **[PVC](./k8s/db/pvc.yaml)** at the first time we apply the deployment. <br />
This system runs on Minikube, which is a single node cluster, thus, I defined RWO as my access mode type. <br />
When we run : 
```
kubectl apply -f k8s/db/pvc.yaml
kubectl apply -f k8s/flask-deployment.yaml
```
The following happens :
<img src="./docs/pics/my-pvc.png" alt="pvc"/>

## Kubernetes Secrets & Configuration Management

*first, let's start with some definitions :* <br /><br />
**Secrets -** Kubernetes objects used to store sensitive information such as passwords, tokens, or keys. <br />
They prevent hardcoding credentials in application code or YAML files. <br /><br />
**Environment Variables (env) -** A way to inject configuration into containers at runtime. <br /><br />
**Secret Reference (secretKeyRef) -** Allows a Pod to retrieve specific values from a Secret. <br /><br />

*Relevance here :* <br />
<br />
Note: usually, we would not save secrets in the manifests. <br />
we would perform something like this :
```Bash
$ kubectl create secret tls sec-tls \
  --cert example-com.crt \
  --key example-com.key
$ kubectl create secret generic sec-tls \
    --from-file tls.crt=example-com.crt \
    --from-file tls.key=example-com.key
```
But this is an internal example project, so in my system I store my credentials for the spells microservice in spells-db-secret, applied in **[```spells-secret.yaml```](./k8s/spells/spells-secret.yaml)**, and referenced in the deployments of both microservices. <br />
This is for example, a reference for my secret : <br />

```Yaml
- name: SPELLS_DB_USER
  valueFrom:
    secretKeyRef:
      name: spells-db-secret
      key: MYSQL_USER
```
This means: <br />
* Credentials are securely stored in Kubernetes
* The container retrieves them dynamically at runtime

This demonstrates: <br />
* Separation of configuration from code
* Secure handling of credentials
* Software-As-A-Service (SAAS) principles application
<br />

## Kubernetes Deployments
*first, let's start with some definitions :* <br /><br />
**Deployment -** A Deployment is a Kubernetes object used to manage and maintain a set of identical Pods. <br />
It ensures that a specified number of replicas are always running and handles updates, scaling, and recovery automatically.<br />
Deployment object doesn't directly manage the Pod objects, but manages them through a ReplicaSet object that’s automatically created when you create the Deployment object. <br /><br />
**Replica -** A replica is a copy of a Pod. <br />
Deployments ensure the desired number of replicas are running at all times. <br /><br />
<img src="./docs/pics/rep-dep.png" alt="mk" style="width:450px;height:200px;"/> <br />
**Self-healing -** If a Pod crashes or is deleted, the Deployment automatically creates a new one to maintain the desired state. <br /><br />
**Rolling Updates -** Deployments allow updating applications without downtime by gradually replacing old Pods with new ones. <br /><br />
**Resource Requests & Limits -** Define how much CPU and memory a container is guaranteed (requests) and the maximum it can use (limits). <br /><br />
**Liveness Probe -** Checks if the application is still running. <br />
If it fails → Kubernetes restarts the container. <br /><br />
**Readiness Probe -** Checks if the application is ready to receive traffic. <br />
If it fails → the Pod is removed from Service load balancing. <br /><br />

*Relevance here :* <br />
This system uses 2 Deployments : <br />
1) **[flask-app Deployment](./k8s/flask-deployment.yaml)**
2) **[spells-db Deployment](./k8s/spells/spells-deployment.yaml)**

### The Flask Deployment:
* Runs the web application container
* Mounts the persistent volume at /data for SQLite
* Uses environment variables (including Secrets) to connect to MySQL
* Defines resource limits (CPU + memory)
<br />

**Includes:**
* ```/health``` → used by liveness probe
* ```/ready``` → used by readiness probe
<br />

**This ensures:**
* The app restarts if it crashes
* The app only receives traffic when ready
* Resource usage is controlled
<br />

### The MySQL Deployment:
* Runs the external database service
* Uses Secrets for credentials
* Exposes port 3306

## Services
*first, let's start with some definitions :* <br /><br />
**Service -** A Service is a Kubernetes object that provides a stable network endpoint to access a set of Pods. <br />
Since Pods are ephemeral (they can be created/destroyed), Services ensure stable communication. <br /><br />
**Kube-proxy -** Kube-proxy is a pod deployed as a DaemonSet in the cluster and subscribes to changes to Endpoint and Services.<br />
kube-proxy programs the Linux kernel to intercept connections made to the service IP.<br />Then, it rewrites the destination and forwards the traffic to the available pods.<br />When you create a Service, kube-proxy programs iptables/IPVS rules for you - You do not deploy kube-proxy yourself : It automatically load-balances traffic for Services. <br /><br />
**ClusterIP Service -** Service type that has a virtual IP address used by kube-proxy as a placeholder to redirect traffic.<br /><br />
**NodePort Service -** Service type that extends ClusterIP, inheriting all of its inner workings and exposing an external port to route external traffic. <br /><br />
**LoadBalancer Service -** Service type that exposes the Service externally using a cloud provider or Minikube tunnel. <br />The load balancer forwards requests to the service's NodePort, which kube-proxy directs to the appropriate pod.<br /><br />
**Service Discovery -** Pods can communicate using Service names as DNS (e.g., spells-service). <br /><br />

*Relevance here :* <br />
<br />
This system uses **2 Services** :<br />
<img src="./docs/pics/svc.png" alt="mk" style="width:390px;height:250px;"/> <br />
<br />

1) **[Flask Service (LoadBalancer)](./k8s/flask-service.yaml)**
2) **[Spells Service (NodePort)](./k8s/spells/spells-service.yaml)**

### Flask Service (LoadBalancer)
* Exposes the web application externally
* Maps:
    * Port 80 → container 5000
* **Traffic Flow :** 
    ```js
        Browser
            ↓
    Minikube LoadBalancer IP
            ↓
    kube-proxy (iptables/IPVS)
            ↓
        Service
            ↓
    Pod 1 / Pod 2 / Pod N
    ```

* Used by:
    * Browser / user access
    * Ingress controller

### Spells Service (NodePort)
* Exposes MySQL database internally and optionally externally
* Maps:
    * Port 3306
* Used by:
    * Flask app via DNS (spells-service)

*Key idea:*
* The Flask app **does NOT connect directly to Pods**
* It connects via the **Service abstraction**, ensuring stability

## Ingress routing
*first, let's start with some definitions :* <br /><br />
**Ingress -** Ingress is a Kubernetes object that manages external access to services within a cluster, typically through HTTP or HTTPS. <br />
It allows us to expose HTTP and HTTPS routes from outside the cluster to services within the cluster.<br />It can route traffic based on the requested host or URL path. <br /><br />
**Ingress Controller -** A component that processes the rules defined in the Ingress resource and acts as a gateway for incoming requests.<br />
It handles routing traffic to the appropriate service based on the specified rules, ensuring that users reach the correct endpoint regardless of the complexity of the backend architecture.<br />The Ingress Controller can also provide additional features like SSL termination, URL rewriting, and authentication. <br />
The controller itself is deployed as a pod within your cluster, you can see it when running ```kubectl get pods -n kube-system```. 
<br /><br />
**Ingress-NGINX Controller -** NGINX is one of the most popular choices for an Ingress controller, and it’s often used for production workloads.<br />The Ingress-NGINX controller is maintained by the Kubernetes community and provides advanced load-balancing, reverse proxy, and SSL termination features.<br /><br />
**Ingress in Minikube -** Minikube provides a built-in Ingress add-on that simplifies the installation process.<br />When we enable this add-on, Minikube automatically installs and configures the Ingress-NGINX controller.<br /> 
All we need to do is run ```minikube addons enable ingress```.<br /><br />
**Ingress Resource -** This is a set of rules for routing external HTTP/S traffic to the services within your cluster.<br />It defines how the requests should be processed and forwarded to the appropriate service based on the URL paths.<br /><br />
**Host-based routing -** Routing traffic based on domain name (e.g., student.local). <br /><br />
**Path-based routing -** Routing based on URL paths (e.g., /api, /login). <br /><br />

*Relevance here :* <br />
<br />
This system uses the Minikube NGINX Ingress Controller with the rules defined in the **[ingress resource](./k8s/ingress.yaml)**. <br />
With rules :

```yaml
  rules:
  - host: student.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: flask-service
            port:
              number: 80
```

Flow:

```
Browser → Ingress → Flask Service → Flask Pod
```

Important:

* In Minikube, Ingress requires:

    ```
    minikube addons enable ingress
    minikube tunnel
    ```
    as referenced in the **[Environment start script](./scripts/start-env.sh)**.
* You also need to map:

    ```
    127.0.0.1 student.local
    ```
in ```/etc/hosts```. <br /> Follow the **[connection script](./scripts/connect.sh)**. <br /><br />
*This demonstrates:*
* Clean external routing
* Separation between external access and internal services

## Network isolation
*first, let's start with some definitions :* <br /><br />
**NetworkPolicy -** A Kubernetes object that controls how Pods communicate with each other and with external traffic. <br /><br />

**Pod Selector -** Defines which Pods the policy applies to. <br /><br />

**Ingress Rules -** Define which incoming traffic is allowed. <br /><br />

**Zero Trust Model -** By default (in secure clusters), Pods should not communicate unless explicitly allowed. <br /><br />

*Relevance here :* <br />
<br />

**This system defines 2 Network Policies :**

1. **[allow-ingress-to-flask](./k8s/network-policy.yaml)**

* Allows traffic to Flask Pods ONLY from:
    * Ingress Controller namespace (ingress-nginx)
<br />

Meaning:

* External traffic must go through Ingress
* Direct access is blocked

2. **[allow-frontend-to-backend](./k8s/pods-network.yaml)**

* Applies to MySQL Pods
* Allows traffic ONLY from:
    * Flask Pods
    * Same namespace

Meaning:

* Database is protected
* Only the application can access it

### This demonstrates:

* Internal service isolation
* Controlled communication between components
* Basic microservice security

*The networking access in the system:<br />*
<img src="./docs/pics/k8s-dia.png" alt="nr" style="width:250px;height:400px;"/> <br />
<br />


## Autoscaling HPA
*first, let's start with some definitions :* <br /><br />
**Horizontal Pod Autoscaler (HPA) -** Automatically adjusts the number of Pod replicas based on resource usage (CPU/memory). <br /><br />
**AutoScaling -** Increasing or decreasing the number of Pods (HPA) or size of resources (VPA) based on demand. <br /><br />
**Metrics -** HPA uses metrics (like CPU utilization) to decide when to scale. <br /><br />

*Relevance here :* <br />
<br />

```js
          +----------------------+
          |   User Traffic       |
          +----------+-----------+
                     |
                     v
          +----------------------+
          |   Flask Pods         |
          | (CPU usage increases)|
          +----------+-----------+
                     |
                     v
          +----------------------+
          |   HPA Controller     |
          | target CPU: 60%      |
          +----------+-----------+
                     |
     +---------------+----------------+
     |                                |
     v                                v
Scale Up                        Scale Down
(traffic high)                 (traffic low)

Pods: 2 → 3 → 4 → ... → 6      Pods: 6 → ... → 2
```

This system defines an [HPA for the Flask application](./k8s/hpa.yaml) :
* Target: ```flask-app Deployment```
* Min replicas: ```2```
* Max replicas: ```6```
* Metric: ```CPU utilization (60%)```

Behavior:

* If CPU usage > 60% → scale up
* If CPU usage drops → scale down

Key insight:

* Even though the Deployment defines ```replicas: 1```,
    the HPA overrides it dynamically
<br /><br />
```mermaid
flowchart LR

Traffic[User Traffic] --> Pods[Flask Pods]

Pods -->|CPU > 60%| ScaleUp[Scale Up]
Pods -->|CPU < 60%| ScaleDown[Scale Down]

ScaleUp --> Pods
ScaleDown --> Pods

HPA[HPA Controller] --> Pods
```
This demonstrates:
* Elastic scaling
* Handling variable load
* Cloud-native design principles


## website
Welcome to wizarding world! a hogwarts student website, with the following architecture : <br />
<img src="./docs/pics/hp-website-arch.gif" alt="web"/>
<br />
for a user the website works as following : 
On opening you get a home page where you can register or login
<br /><img src="./docs/pics/homepage.gif"/><br />
if you choose to register, you will fill the following form and add your new user to the users database 
<br /><img src="./docs/pics/antartica-register.gif"/><br />
If you login, you will be required to provide valid credentials and enter a session for this user, with a welcome page recieving the user in session
<br /><img src="./docs/pics/antartica-login.gif"/><br />
From there you would have the "Students", "Spells" and "Logout" options. <br />
**Students** - shows a list of all student details and allows you to delete any student but yourself
<br /><img src="./docs/pics/antartica-student-list.gif"/><br />
**Spells** - Shows you all spells, you can filter "mine" to only see spells from the house of the user in session,
For example, on a Griffindor student :
<br /><img src="./docs/pics/antartica-spells.gif"/><br />
and on a Ravenclaw student : 
<br /><img src="./docs/pics/jendi-spells.gif"/><br />

In addition to that you have a **Back** option to return to the former page.

## Databases and database actions in this project
this projects has 2 databases 
**Key architectural idea**

the data layer is intentionally split :

| **Data Type**	        | **Database**   	| **Reason**                |
| --------------------- | ----------------- | ------------------------- |
| User data (dynamic)	| SQLite            | Simple, local persistence |
| Spell data (static)	| MySQL	            | Separate external service |

This is a classic microservice data separation pattern. <br />
Dynamic data stays close to the app, Static data lives in a dedicated service. <br />
<img src="./docs/pics/db-2-dia.png" alt="db2" style="width:440px;height:230px;"/>
<br />


### **Actions on Dynamic database in this system**
| **Action** | **where it happens** | **What it demonstrates** |
| ----------------------- | -------------------- | ------------------------- |
| Database initialization |	```init_db()``` (app startup) |	Automatic schema creation |
| Create user |	```/signup``` route ```POST``` (```INSERT INTO users```) |	Write operations, form → DB persistence |
| Authenticate user | ```/login``` route (```SELECT password FROM users```)	| Credential validation |
| Read user list |	```/students``` route (```SELECT id, first_name...```) | Data retrieval rendering UI |
| Delete user | ```/delete_student/<id>``` (```DELETE FROM users```) | Controlled data deletion with business logic (self-protection) |
| Read user metadata |	```/spells?filter=mine``` |	Cross-feature DB usage (user → filter logic) |
<br />

### **Actions on Static database in this system**
| **Action** | **where it happens** | **What it demonstrates** |
| ----------------------- | -------------------- | ------------------------- |
| Create DB & tables | ```spells_db.sql``` | Infrastructure-as-code for DB setup |
| Seed data | ```INSERT INTO spells``` | Preloaded dataset |
| Full data read | ```/spells``` (```SELECT * FROM spells```) | Service-to-service DB query |
| Filtered read | ```/spells?filter=mine``` (```WHERE color = %s```) | Dynamic query based on user in session data |
| Health check | ```/check_spells``` | Dependency validation |

## 🌐 What the Website Demonstrates
### Full user lifecycle
```
Register → Login → Session → Logout
```
### Session-aware behavior
* Personalized responses
* Protected actions (e.g., cannot delete yourself)
* Filtered data (/spells?filter=mine)
### Real database operations (CRUD)
* Create users
* Read data
* Delete with business rules
### Microservice communication
```
Flask → MySQL via internal Service (DNS-based)
```
```mermaid
sequenceDiagram
    participant U as User
    participant I as Ingress
    participant S as Flask Service
    participant P as Flask Pod
    participant DB1 as SQLite
    participant DB2 as MySQL

    U->>I: HTTP request (student.local)
    I->>S: Route request
    S->>P: Forward to Pod
    P->>DB1: Authenticate user
    P->>DB2: Fetch spells
    DB1-->>P: User data
    DB2-->>P: Spell data
    P-->>U: Response (HTML)
```
