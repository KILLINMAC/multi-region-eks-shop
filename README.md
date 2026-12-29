Multi-Region EKS E-Commerce Platform

A Multi-Region, Highly Available Cloud-Native E-Commerce Platform on AWS using Terraform, Kubernetes, Jenkins, Argo CD and Route 53.

<p align="center">
<img src="horiozontal.png" alt="Multi-Region EKS Shop Architecture" width="100%">
</p>

<p align="center">
<img src="https://img.shields.io/badge/AWS-Cloud%20Infrastructure-orange?logo=amazonaws" />
<img src="https://img.shields.io/badge/Kubernetes-EKS-326CE5?logo=kubernetes" />
<img src="https://img.shields.io/badge/Terraform-Infrastructure%20as%20Code-7B42BC?logo=terraform" />
<img src="https://img.shields.io/badge/Jenkins-CI%2FCD-D24939?logo=jenkins" />
<img src="https://img.shields.io/badge/Argo%20CD-GitOps-EF7B4D?logo=argo" />
<img src="https://img.shields.io/badge/Architecture-Multi--Region-success" />
</p>

1. Project Overview

This project demonstrates the design and implementation of a multi-region e-commerce platform using Amazon Web Services (AWS) and modern DevOps practices.

The infrastructure is deployed across two AWS regions, with independent Amazon Elastic Kubernetes Service (EKS) clusters running the application.

The solution combines Infrastructure as Code (IaC), Continuous Integration and Continuous Delivery (CI/CD), GitOps, container orchestration, and DNS-based failover to provide a resilient application deployment architecture.

Instead of relying on a single Kubernetes cluster in one AWS region, the platform maintains application deployments in two geographically separated regions.

Deployment Regions
Configuration	Primary Region	Secondary Region
AWS Region	ap-south-1	us-east-1
AWS Location	Mumbai, India	North Virginia, USA
Kubernetes Platform	Amazon EKS	Amazon EKS
Cluster Name	project-eks	project-eks-us-east-1
Application	E-commerce	E-commerce
Traffic Management	Route 53	Route 53
Project Goals
Provision repeatable AWS infrastructure using Terraform.
Deploy Kubernetes clusters across multiple AWS regions.
Automate application build and image publishing through Jenkins.
Store container images in Amazon Elastic Container Registry (ECR).
Implement GitOps-based application deployments using Argo CD.
Manage application traffic using Amazon Route 53.
Demonstrate regional failover through an independent secondary deployment.
Provide an end-to-end DevOps implementation, from infrastructure provisioning to application availability.
2. Architecture Overview

The architecture consists of four major layers:

Infrastructure provisioning layer.
CI/CD and container image management layer.
Kubernetes application deployment layer.
DNS-based traffic management and failover layer.
High-Level Architecture
mermaid
flowchart TB
    USERS["End Users"]
    DNS["Amazon Route 53<br/>DNS Routing and Failover"]

    USERS --> DNS

    subgraph AWS["AWS Cloud Infrastructure"]

        subgraph MUMBAI["Primary Region - Mumbai (ap-south-1)"]
            R53M["Primary DNS Target"]
            LBM["External Load Balancer"]
            EKSM["Amazon EKS Cluster<br/>project-eks"]
            PODM["E-commerce Application<br/>Kubernetes Workloads"]

            R53M --> LBM
            LBM --> EKSM
            EKSM --> PODM
        end

        subgraph VIRGINIA["Secondary Region - North Virginia (us-east-1)"]
            R53V["Secondary DNS Target"]
            LBV["External Load Balancer"]
            EKSV["Amazon EKS Cluster<br/>project-eks-us-east-1"]
            PODV["E-commerce Application<br/>Kubernetes Workloads"]

            R53V --> LBV
            LBV --> EKSV
            EKSV --> PODV
        end

        DNS --> R53M
        DNS -. "Failover" .-> R53V

        ECR["Amazon ECR<br/>Container Image Registry"]

        ECR --> EKSM
        ECR --> EKSV
    end

    subgraph DEVOPS["DevOps and Automation"]
        GIT["GitHub Repository"]
        JENKINS["Jenkins CI/CD"]
        DOCKER["Docker Image Build"]
        TERRAFORM["Terraform"]
        ARGO["Argo CD<br/>GitOps"]

        GIT --> JENKINS
        JENKINS --> DOCKER
        DOCKER --> ECR
        GIT --> ARGO
        ARGO --> EKSM
        ARGO --> EKSV
        TERRAFORM --> MUMBAI
        TERRAFORM --> VIRGINIA
    end

Architecture Explanation

1. Infrastructure Provisioning — Terraform

Terraform provisions the underlying AWS infrastructure.

It is responsible for creating and managing infrastructure components such as:

Amazon S3 buckets for Terraform state.
EC2 infrastructure for Jenkins.
Amazon ECR repositories.
Amazon EKS clusters.
Supporting AWS networking and IAM resources.
Route 53 DNS infrastructure.

Infrastructure definitions are maintained as code, allowing repeatable provisioning and lifecycle management.

2. CI/CD Layer — Jenkins

Jenkins acts as the automation server.

It executes pipeline jobs that automate infrastructure provisioning, container image creation, image publishing, and application build workflows.

The repository contains Jenkins pipeline definitions for ECR, EKS, and application services.

3. Container Registry — Amazon ECR

Amazon ECR provides a centralized location for storing Docker container images.

Jenkins builds application images and pushes them to ECR. The images can subsequently be consumed by Kubernetes workloads running in either AWS region.

4. Container Orchestration — Amazon EKS

Two independent EKS clusters run the application:

Mumbai: project-eks
North Virginia: project-eks-us-east-1

Each cluster provides its own Kubernetes control plane and application workloads.

Kubernetes manages application pods, deployments, services, and workload availability within each cluster.

5. Application Delivery — Argo CD

Argo CD implements GitOps-based continuous delivery.

It monitors the Kubernetes configuration maintained in Git and synchronizes the desired application state with the corresponding EKS clusters.

The Mumbai Argo CD installation also manages the Virginia cluster through its registered Kubernetes context.

6. DNS Management — Amazon Route 53

Route 53 provides DNS-based traffic management between the two regional application endpoints.

The DNS infrastructure is configured through Terraform.

The primary and secondary endpoints are associated with the respective regional load balancers. Health checks and failover routing determine when traffic should be directed to the secondary endpoint.

3. End-to-End Application Request Flow

Understanding the request flow helps explain how the infrastructure components work together.

mermaid
sequenceDiagram
    participant U as User
    participant R as Route 53
    participant L as Regional Load Balancer
    participant E as Amazon EKS
    participant P as Application Pod

    U->>R: Request application domain
    R->>R: Evaluate DNS routing and health
    R->>L: Return selected regional endpoint
    U->>L: HTTPS/HTTP application request
    L->>E: Forward request
    E->>P: Route to healthy application pod
    P-->>U: Application response

    Note over R: If primary health checks fail,<br/>DNS can return the secondary endpoint.

Normal Operation
A user accesses the application domain.
Route 53 resolves the domain using its configured routing policy.
The user connects to the selected regional load balancer.
The load balancer forwards the request to the EKS application service.
Kubernetes routes the request to an available application pod.
The application processes the request and returns a response.
Failover Operation

If the primary endpoint becomes unhealthy according to the configured Route 53 health-check and failover policy, DNS can direct subsequent resolutions to the secondary region.

The Virginia EKS cluster already hosts its own application deployment, allowing it to serve traffic independently of the Mumbai cluster.

Important: DNS failover is not instantaneous. DNS caching, health-check detection intervals, and application dependencies influence recovery time. Existing client connections may also remain associated with the previous endpoint.

4. Technology Stack
Technology	Responsibility
AWS	Cloud infrastructure
Terraform	Infrastructure as Code
Amazon EKS	Managed Kubernetes
Kubernetes	Application orchestration
Docker	Application containerization
Amazon ECR	Container image storage
Jenkins	CI/CD automation
GitHub	Source code and deployment configuration
Argo CD	GitOps continuous delivery
Amazon Route 53	DNS routing and failover
Amazon S3	Terraform remote state
Amazon EC2	Jenkins server and management host
5. Repository Structure
text
multi-region-eks-shop/
│
├── argocd/
│   └── Argo CD application configurations
│
├── dns/
│   └── Route 53 and DNS Terraform configuration
│
├── ecr-terraform/
│   └── ECR infrastructure and Jenkins pipeline
│
├── eks-ap-south-1/
│   └── Mumbai EKS infrastructure and pipeline
│
├── image_architecture/
│   └── Architecture diagrams
│
├── jenkinsfiles/
│   └── Application CI/CD pipeline definitions
│
├── jobs/
│   └── Jenkins job configurations
│
├── kubernetes-files/
│   └── Kubernetes application manifests
│
├── main_ec2/
│   └── Jenkins EC2 infrastructure
│
├── s3-buckets/
│   └── Terraform state bucket infrastructure
│
├── src/
│   └── Application source code
│
├── us/
│   └── North Virginia EKS infrastructure
│
├── multi_region-zero_downtime/
│   └── Additional multi-region deployment resources
│
├── notes/
│   └── Project notes
│
├── jenkins-eks
│
├── horiozontal.png
│
├── START-HERE.md
│
└── README.md

Important Directories
Directory	Description
s3-buckets/	Provisions storage infrastructure for Terraform state.
main_ec2/	Provisions the EC2 instance used for Jenkins and infrastructure operations.
ecr-terraform/	Contains ECR provisioning configuration and its Jenkins pipeline.
eks-ap-south-1/	Contains Mumbai EKS infrastructure configuration.
us/	Contains North Virginia infrastructure configuration.
jenkinsfiles/	Contains Jenkins pipelines for application services.
argocd/	Contains Argo CD application configurations.
kubernetes-files/	Contains Kubernetes deployment configuration.
dns/	Contains DNS and Route 53 Terraform configuration.
src/	Contains application source code.
6. CI/CD and GitOps Implementation

The project separates infrastructure and application delivery responsibilities.

Jenkins handles automation and image creation, while Argo CD manages the desired application state inside Kubernetes.

CI/CD Workflow
mermaid
flowchart TD
    A["Developer"] --> B["GitHub Repository"]
    B --> C["Jenkins Pipeline"]
    C --> D["Application Build"]
    D --> E["Docker Image"]
    E --> F["Amazon ECR"]

    F --> G["Updated Image Reference<br/>in Deployment Configuration"]

    G --> H["Git Repository"]
    H --> I["Argo CD"]

    I --> J["Mumbai EKS"]
    I --> K["Virginia EKS"]

    J --> L["Running Application"]
    K --> L

Jenkins Responsibilities

Jenkins is responsible for:

Automating infrastructure provisioning.
Building application artifacts.
Building Docker images.
Publishing images to Amazon ECR.
Executing service-specific pipelines.
Supporting infrastructure lifecycle operations.
Jenkins Pipeline Organization

The deployment guide defines Jenkins jobs for:

Pipeline	Repository Path	Purpose
ECR	ecr-terraform/ecr-jenkinfile	ECR infrastructure
Mumbai EKS	eks-ap-south-1/eks-jenkinsfile	Mumbai cluster infrastructure
Application services	jenkinsfiles/<service>-jenkinsfile	Service-specific application pipelines

The application pipelines should be configured individually as Pipeline Script from SCM jobs.

Argo CD Responsibilities

Argo CD manages application delivery through GitOps.

Its responsibilities include:

Monitoring application configuration in Git.
Comparing the desired state with the current Kubernetes state.
Applying required changes to the clusters.
Maintaining synchronization.
Performing automated reconciliation when configured.

The Mumbai cluster hosts Argo CD, and the Virginia cluster is registered as an additional deployment destination.

This allows centralized application management across both regions.

7. Prerequisites

Before beginning the deployment, prepare the following.

Local Environment

Install:

Git
AWS CLI
Terraform
Docker
kubectl
AWS Account

You need an AWS account with permissions to manage:

EC2
IAM
S3
EKS
ECR
Elastic Load Balancing
Route 53
VPC and networking resources

Ensure that the required EC2, EKS, and networking service quotas are available in both regions.

Additional Requirements
GitHub repository access.
GitHub Personal Access Token with appropriate repository permissions.
EC2 SSH key pair.
Registered domain name.
Jenkins administrative access.
Appropriate AWS IAM permissions for Terraform and Kubernetes operations.
8. Deployment Guide

The deployment must be performed in the correct order because several infrastructure components depend on resources created in earlier stages.

The detailed operational checklist is maintained in START-HERE.md.

Phase 1: Configure AWS CLI

Configure AWS credentials:

bash
aws configure


Set the default region:

text
ap-south-1


Verify the AWS identity:

bash
aws sts get-caller-identity


Ensure the returned AWS account is the intended deployment account.

Check the Ubuntu AMI configured for the Jenkins EC2 instance:

bash
aws ec2 describe-images \
  --region ap-south-1 \
  --image-ids <UBUNTU_AMI_ID> \
  --query "Images[0].Name"


If the configured AMI is unavailable, update the AMI ID in main_ec2/variables.tf.

Phase 2: Provision Terraform State Infrastructure

Navigate to the S3 infrastructure directory:

bash
cd s3-buckets


Initialize Terraform:

bash
terraform init


Review the planned infrastructure:

bash
terraform plan


Provision the resources:

bash
terraform apply


This creates the S3 infrastructure used for Terraform state management.

The state bucket must exist before initializing the other Terraform configurations that depend on it.

Phase 3: Provision the Jenkins EC2 Instance

Navigate to:

bash
cd ../main_ec2


Initialize Terraform:

bash
terraform init


Review the deployment:

bash
terraform plan


Create the EC2 infrastructure:

bash
terraform apply


Record the jumphost_public_ip output.

This instance will be used for Jenkins access and infrastructure administration.

Wait for the instance initialization and Jenkins installation to complete.

Phase 4: Configure Jenkins

Connect to the EC2 instance using the configured SSH key:

bash
ssh -i <EC2_KEY.pem> ubuntu@<JENKINS_PUBLIC_IP>


Retrieve the initial Jenkins administrator password:

bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword


Access Jenkins:

text
http://<JENKINS_PUBLIC_IP>:8080


Complete the Jenkins initial setup and install the suggested plugins.

Configure GitHub Credentials

Navigate to:

text
Manage Jenkins
    → Credentials
        → System
            → Global credentials
                → Add Credentials


Configure:

Field	Value
Kind	Secret text
ID	git-tokan
Secret	GitHub Personal Access Token

Use an appropriately scoped GitHub token. Do not store credentials in Jenkinsfiles or source code.

Create Jenkins Jobs

Create jobs using:

text
New Item
    → Pipeline
        → Pipeline script from SCM


Configure:

Setting	Value
SCM	Git
Repository	https://github.com/KILLINMAC/multi-region-eks-shop.git
Branch	*/master
Script Path	Pipeline file path

Create the following jobs:

Infrastructure pipelines

text
ecr-terraform/ecr-jenkinfile

eks-ap-south-1/eks-jenkinsfile


For initial provisioning, configure the pipeline action as:

text
ACTION = apply


Application pipelines

Configure the service-specific Jenkinsfiles under:

text
jenkinsfiles/


Create and execute these jobs individually, following the deployment guide.

Phase 5: Provision the Mumbai EKS Cluster

The Mumbai EKS infrastructure is managed through the Jenkins pipeline associated with:

text
eks-ap-south-1/eks-jenkinsfile


Execute the pipeline with:

text
ACTION = apply


Once provisioning completes, configure kubectl access:

bash
aws eks update-kubeconfig \
  --region ap-south-1 \
  --name project-eks \
  --alias mumbai


Verify the cluster connection:

bash
kubectl --context mumbai get nodes

Phase 6: Provision the North Virginia EKS Cluster

Clone the repository on the management server if it is not already available:

bash
git clone https://github.com/KILLINMAC/multi-region-eks-shop.git


Navigate to the Virginia infrastructure directory:

bash
cd multi-region-eks-shop/us


Initialize Terraform:

bash
terraform init


Review the infrastructure plan:

bash
terraform plan


Provision the secondary region:

bash
terraform apply


Configure kubectl access:

bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name project-eks-us-east-1 \
  --alias virginia


Verify:

bash
kubectl --context virginia get nodes


At this stage, both regional Kubernetes clusters should be available.

Phase 7: Install Argo CD

Argo CD is installed on the Mumbai EKS cluster.

Select the Mumbai context:

bash
kubectl config use-context mumbai


Create the namespace:

bash
kubectl create namespace argocd


Install Argo CD:

bash
kubectl apply \
  --namespace argocd \
  --server-side \
  --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml


Expose the Argo CD server through a LoadBalancer service:

bash
kubectl patch svc argocd-server \
  -n argocd \
  -p '{"spec":{"type":"LoadBalancer"}}'


Install the Argo CD CLI:

bash
curl -sSL \
  -o /tmp/argocd \
  https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64

sudo install -m 555 /tmp/argocd /usr/local/bin/argocd


Retrieve the Argo CD server address:

bash
kubectl get svc argocd-server -n argocd


Retrieve the initial administrator password:

bash
kubectl get secret argocd-initial-admin-secret \
  -n argocd \
  -o jsonpath="{.data.password}" | base64 -d

echo


Log in:

bash
argocd login <ARGOCD_SERVER_ADDRESS> \
  --username admin \
  --insecure


For production use, configure TLS and secure access instead of relying on insecure connections.

Phase 8: Register the Virginia Cluster with Argo CD

Ensure that both Kubernetes contexts are configured.

bash
kubectl config get-contexts


Select Mumbai:

bash
kubectl config use-context mumbai


Register Virginia:

bash
argocd cluster add virginia --name virginia


This allows Argo CD to deploy applications to the secondary EKS cluster.

Apply the repository's Argo CD application definitions:

bash
kubectl apply -f argocd/


Verify the applications:

bash
argocd app list


Check synchronization status:

bash
argocd app get shop-mumbai
argocd app get shop-virginia


The application workloads should now be managed by Argo CD across both regions.

Phase 9: Retrieve Regional Application Endpoints

Retrieve the external frontend service address from Mumbai:

bash
kubectl --context mumbai \
  get svc frontend-external \
  -n prod


Retrieve the external frontend service address from Virginia:

bash
kubectl --context virginia \
  get svc frontend-external \
  -n prod


Record both external load balancer addresses.

These are required for DNS configuration.

Phase 10: Configure Route 53 DNS Failover

Navigate to the DNS Terraform directory:

bash
cd ~/multi-region-eks-shop/dns


Initialize Terraform:

bash
terraform init


Provision the DNS infrastructure using the regional load balancer addresses:

bash
terraform plan \
  -var="mumbai_lb=<MUMBAI_LOAD_BALANCER_ADDRESS>" \
  -var="virginia_lb=<VIRGINIA_LOAD_BALANCER_ADDRESS>"


Apply:

bash
terraform apply \
  -var="mumbai_lb=<MUMBAI_LOAD_BALANCER_ADDRESS>" \
  -var="virginia_lb=<VIRGINIA_LOAD_BALANCER_ADDRESS>"


Terraform will configure the Route 53 DNS infrastructure.

After deployment:

Retrieve the four Route 53 name servers.
Log in to your domain registrar.
Replace the existing domain name servers with the Route 53 name servers.
Wait for DNS propagation.
Verify that the application domain resolves correctly.
9. Multi-Region Failover Implementation

One of the main objectives of this project is to demonstrate regional application availability through DNS-based failover.

Both regions maintain independent Kubernetes deployments and external application endpoints.

Normal State
text
                  User
                    |
                    v
               Route 53
                    |
                    v
             Mumbai Region
                    |
                    v
               Load Balancer
                    |
                    v
              Mumbai EKS
                    |
                    v
              Frontend Pods

Failover State
text
                  User
                    |
                    v
               Route 53
                    |
          Primary Unhealthy
                    |
                    v
             Virginia Region
                    |
                    v
               Load Balancer
                    |
                    v
             Virginia EKS
                    |
                    v
              Frontend Pods

Failover Testing

The repository includes a controlled frontend failure test.

Before performing the test, verify that:

Both EKS clusters are operational.
Both frontend deployments are healthy.
Both regional external endpoints are accessible.
Route 53 DNS configuration is active.

Argo CD automated synchronization must temporarily be disabled for the Mumbai application. Otherwise, Argo CD may automatically restore the scaled-down deployment.

Disable automated synchronization:

bash
argocd app set shop-mumbai --sync-policy none


Scale the Mumbai frontend deployment to zero:

bash
kubectl --context mumbai \
  scale deployment frontend \
  -n prod \
  --replicas=0


Verify the deployment:

bash
kubectl --context mumbai \
  get deployment frontend \
  -n prod


Wait for the configured health-check and DNS failover behavior to take effect.

Test the application again using the domain name.

The Virginia region should serve subsequent requests once Route 53 recognizes the primary endpoint as unhealthy and returns the secondary endpoint.

Restore the Primary Region

Re-enable Argo CD automated synchronization:

bash
argocd app set shop-mumbai \
  --sync-policy automated \
  --self-heal \
  --auto-prune


Verify that the Mumbai deployment has returned to its desired state:

bash
kubectl --context mumbai \
  get pods -n prod


Note: This test demonstrates application-level failover behavior. It does not prove that every type of regional outage, data loss scenario, or existing client connection is automatically recovered.

10. Verification and Validation

After completing the deployment, perform the following checks.

Infrastructure Verification
bash
aws eks list-clusters --region ap-south-1

aws eks list-clusters --region us-east-1

Kubernetes Verification
bash
kubectl --context mumbai get nodes

kubectl --context virginia get nodes

Application Verification
bash
kubectl --context mumbai get all -n prod

kubectl --context virginia get all -n prod

Argo CD Verification
bash
argocd app list

External Endpoint Verification
bash
kubectl --context mumbai get svc -n prod

kubectl --context virginia get svc -n prod

DNS Verification
bash
dig <YOUR_DOMAIN>


Confirm that the domain resolves to the expected regional endpoint according to the configured routing policy and health status.

11. Security Considerations

Security should be considered throughout the infrastructure lifecycle.

Recommended practices include:

Use IAM roles instead of hardcoded AWS credentials.
Follow the principle of least privilege.
Store GitHub tokens and sensitive credentials in Jenkins Credentials.
Never commit secrets, access keys, or private SSH keys.
Restrict Jenkins access through security groups and secure authentication.
Use HTTPS and valid TLS certificates for application and administrative endpoints.
Protect Terraform remote state and enable appropriate state encryption.
Restrict EKS API access.
Secure Argo CD administrative access.
Review container images for vulnerabilities before deployment.

The initial deployment guide uses HTTP for Jenkins and an insecure Argo CD CLI login option. These are setup shortcuts and should be replaced with secured access configurations before production use.

12. Infrastructure Cleanup

AWS resources such as EKS clusters, EC2 instances, load balancers, and networking components can generate ongoing costs.

When the environment is no longer required, destroy resources in dependency order.

Important: The cleanup procedure below follows the repository's deployment guide. Confirm that the environment is safe to delete before proceeding.

Step 1: Destroy DNS Infrastructure
bash
cd ~/multi-region-eks-shop/dns

terraform destroy \
  -var="mumbai_lb=<MUMBAI_LOAD_BALANCER_ADDRESS>" \
  -var="virginia_lb=<VIRGINIA_LOAD_BALANCER_ADDRESS>"

Step 2: Delete Argo CD Applications
bash
argocd app delete shop-mumbai

argocd app delete shop-virginia

Step 3: Remove the Argo CD LoadBalancer Service
bash
kubectl --context mumbai \
  delete svc argocd-server \
  -n argocd

Step 4: Destroy the Virginia Infrastructure
bash
cd ~/multi-region-eks-shop/us

terraform destroy

Step 5: Destroy Mumbai EKS and ECR

Use the corresponding Jenkins infrastructure pipelines.

Set:

text
ACTION = destroy


Execute the EKS cleanup before the ECR cleanup.

Step 6: Destroy the Jenkins EC2 Instance

From the local environment:

bash
cd main_ec2

terraform destroy

Step 7: Destroy Terraform State Storage

First empty both S3 buckets, including all object versions.

Then:

bash
cd s3-buckets

terraform destroy


Terraform state storage should be removed only after all dependent infrastructure has been successfully destroyed.

13. Limitations and Production Considerations

This project demonstrates multi-region application deployment and DNS-based failover. A production environment would require additional engineering around the following areas.

Area	Production consideration
Data persistence	Database replication and consistency across regions
Application state	Session management and shared state
Failover	Measured RTO and RPO
DNS	Health-check configuration and DNS caching
Security	TLS, IAM hardening and network segmentation
Observability	Centralized logs, metrics and alerting
CI/CD	Image tagging, promotion and rollback strategy
Disaster recovery	Regular recovery exercises
Availability	Capacity planning in both regions

In particular, deploying application workloads in two regions does not automatically replicate application data. Database and persistent storage recovery must be designed separately.

14. Learning Outcomes

This project demonstrates practical implementation of:

AWS cloud infrastructure management.
Terraform-based infrastructure automation.
Multi-region Amazon EKS architecture.
Docker containerization.
Jenkins CI/CD pipeline development.
Amazon ECR image management.
Kubernetes deployment and service management.
GitOps using Argo CD.
Cross-cluster application management.
Route 53 DNS-based failover.
Infrastructure lifecycle management.
Disaster recovery concepts.
15. Documentation and References
Repository: https://github.com/KILLINMAC/multi-region-eks-shop
Deployment Instructions: START-HERE.md
AWS EKS: https://docs.aws.amazon.com/eks/
Terraform: https://developer.hashicorp.com/terraform/docs
Jenkins: https://www.jenkins.io/doc/
Argo CD: https://argo-cd.readthedocs.io/
Amazon ECR: https://docs.aws.amazon.com/ecr/
Amazon Route 53: https://docs.aws.amazon.com/route53/
Author

KILLINMAC

GitHub: https://github.com/KILLINMAC

This project was developed to explore real-world DevOps practices, AWS infrastructure automation, Kubernetes orchestration, GitOps, and multi-region application availability.

If you find this project useful, consider giving the repository a star!