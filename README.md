🚀 Multi-Region EKS E-Commerce Platform

<p align="center">
<b>Building resilient, scalable and highly available applications across AWS regions.</b>
</p>

<p align="center">
<img src="horiozontal.png" width="100%" alt="Multi-Region AWS Architecture"/>
</p>

<p align="center">
<img src="https://img.shields.io/badge/AWS-Cloud-orange?logo=amazonaws"/>
<img src="https://img.shields.io/badge/Kubernetes-EKS-326CE5?logo=kubernetes"/>
<img src="https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform"/>
<img src="https://img.shields.io/badge/Jenkins-CI%2FCD-D24939?logo=jenkins"/>
<img src="https://img.shields.io/badge/ArgoCD-GitOps-EF7B4D?logo=argo"/>
</p>

🌍 Overview

A multi-region e-commerce application deployed across two AWS regions using Amazon EKS.

The project demonstrates infrastructure automation, CI/CD, GitOps, container orchestration, and DNS-based regional failover.

The goal: Maintain application availability even when the primary regional endpoint becomes unhealthy.

🏗️ Architecture
mermaid
flowchart TB
    U["🌐 Users"] --> R["Amazon Route 53"]

    R --> M["🇮🇳 Mumbai<br/>ap-south-1"]
    R -. "DNS Failover" .-> V["🇺🇸 Virginia<br/>us-east-1"]

    M --> E1["Load Balancer"]
    V --> E2["Load Balancer"]

    E1 --> K1["Amazon EKS"]
    E2 --> K2["Amazon EKS"]

    K1 --> A1["E-Commerce Application"]
    K2 --> A2["E-Commerce Application"]

    J["Jenkins CI/CD"] --> C["Docker / Amazon ECR"]
    C --> K1
    C --> K2

    G["GitHub"] --> AR["Argo CD"]
    AR --> K1
    AR --> K2

    T["Terraform"] --> M
    T --> V

How It Works
Terraform: Provisions AWS infrastructure.
Jenkins: Automates infrastructure and application pipelines.
Docker: Packages application services.
Amazon ECR: Stores container images.
Amazon EKS: Runs application workloads in both regions.
Argo CD: Synchronizes Kubernetes deployments through GitOps.
Route 53: Manages DNS routing and regional failover.
⚙️ Technology Stack
Category	Technologies
Cloud	AWS
Infrastructure	Terraform
Containerization	Docker
Orchestration	Kubernetes, EKS
CI/CD	Jenkins
Registry	Amazon ECR
GitOps	Argo CD
DNS	Route 53
State Management	Amazon S3
📁 Project Structure
text
multi-region-eks-shop/
├── argocd/
├── dns/
├── ecr-terraform/
├── eks-ap-south-1/
├── image_architecture/
├── jenkinsfiles/
├── jobs/
├── kubernetes-files/
├── main_ec2/
├── s3-buckets/
├── src/
├── us/
├── multi_region-zero_downtime/
├── notes/
├── START-HERE.md
└── README.md

🚀 Deployment

Prerequisites

AWS CLI
Terraform
Docker
kubectl
AWS account
GitHub credentials
Registered domain name

Deployment sequence

Provision Terraform state storage (S3).
Deploy Jenkins EC2 infrastructure.
Configure Jenkins and pipeline jobs.
Provision Mumbai EKS cluster.
Provision Virginia EKS cluster.
Install Argo CD and register the secondary cluster.
Deploy application workloads.
Configure Route 53 DNS failover.

For complete commands and configuration, follow the START-HERE.md deployment guide.

🔄 CI/CD & GitOps
text
Developer → GitHub → Jenkins
                       |
                  Docker Build
                       |
                  Amazon ECR
                       |
                    Argo CD
                    /     \
               Mumbai    Virginia
                 EKS       EKS


Jenkins handles build and automation workflows, while Argo CD manages application deployment and synchronization across both clusters.

🌐 High Availability & Failover

Both AWS regions maintain independent application deployments.

Mumbai acts as the primary region.
Virginia provides a secondary application deployment.
Route 53 health checks support DNS-based failover.
The secondary region can serve traffic when the primary endpoint becomes unhealthy.

DNS failover is subject to health-check detection and DNS caching. Application data replication is a separate concern.

🎯 What This Project Demonstrates
Multi-region AWS architecture.
Infrastructure as Code.
Kubernetes cluster management.
Automated CI/CD pipelines.
GitOps deployment strategies.
DNS-based disaster recovery.
Cloud infrastructure automation.
👨‍💻 Author

KILLINMAC

GitHub Profile

<p align="center">
⭐ If you find this project interesting, consider giving it a star!
</p>

<p align="center">
<i>Automate. Deploy. Scale. Stay Resilient.</i>
</p>