# Start here

Region 1: Mumbai (ap-south-1). Region 2: N. Virginia (us-east-1).
Do each step in order. Stop and ask for help if one fails.

## Part A: on your computer
1. Install Git, AWS CLI and Terraform.
2. Create an empty PUBLIC repo named `skullt-shop-multiregion` on GitHub (no README).
3. Open Git Bash in this folder and run:

       git config --global user.name "KILLINMAC"
       git config --global user.email "awesomeonkill@gmail.com"
       git init -b master
       git add .
       git commit -m "Initial commit"
       git remote add origin https://github.com/KILLINMAC/skullt-shop-multiregion.git
       git push -u origin master

4. Run `aws configure` (region: ap-south-1), then `aws sts get-caller-identity`.
   The account must be 743610859890.
5. Check the server image exists (should print an Ubuntu name):

       aws ec2 describe-images --region ap-south-1 --image-ids ami-07a00cf47dbbc844c --query "Images[0].Name"

   If it fails, pick an Ubuntu 24.04 AMI ID in the EC2 console and put it in
   `main_ec2/variables.tf`, then commit and push.
6. Create the state buckets, then the server:

       cd s3-buckets && terraform init && terraform apply
       cd ../main_ec2 && terraform init && terraform apply

   Note the `jumphost_public_ip` it prints.

## Part B: Jenkins
7. Wait about 10 minutes, then connect to the server with your BeX2 key
   (user `ubuntu`).
8. Open http://SERVER_IP:8080. Get the password with
   `sudo cat /var/lib/jenkins/secrets/initialAdminPassword`.
   Install the suggested plugins.
9. Manage Jenkins > Credentials > Global > Add: kind `Secret text`,
   ID `git-tokan`, secret = a GitHub token with Contents read and write access.
10. Create each job as `Pipeline script from SCM`, repo
    https://github.com/KILLINMAC/skullt-shop-multiregion.git, branch `*/master`.
    - `ecr-terraform/ecr-jenkinfile` (ACTION = apply)
    - `eks-ap-south-1/eks-jenkinsfile` (ACTION = apply)
    - `jenkinsfiles/<service>-jenkinsfile`, all 11, ONE AT A TIME

## Part C: second region (on the server)
11. Run:

        git clone https://github.com/KILLINMAC/skullt-shop-multiregion.git
        cd skullt-shop-multiregion/us && terraform init && terraform apply
        cd ..

## Part D: Argo CD (on the server)
12. Install on Mumbai:

        aws eks update-kubeconfig --region ap-south-1 --name project-eks --alias mumbai
        kubectl create namespace argocd
        kubectl apply -n argocd --server-side --force-conflicts -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
        kubectl patch svc argocd-server -n argocd -p '{"spec":{"type":"LoadBalancer"}}'

13. Install the Argo CD command line tool:

        curl -sSL -o /tmp/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
        sudo install -m 555 /tmp/argocd /usr/local/bin/argocd

14. Get the address and password, then log in (it asks for the password):

        kubectl get svc argocd-server -n argocd
        kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d; echo
        argocd login ADDRESS --username admin --insecure

15. Add Virginia and deploy both:

        aws eks update-kubeconfig --region us-east-1 --name project-eks-us-east-1 --alias virginia
        kubectl config use-context mumbai
        argocd cluster add virginia --name virginia
        kubectl apply -f argocd/

16. Get your website addresses (EXTERNAL-IP):

        kubectl --context mumbai get svc frontend-external -n prod
        kubectl --context virginia get svc frontend-external -n prod

## Part E: domain failover (on the server)
17. Use the two EXTERNAL-IP addresses from step 16:

        cd ~/skullt-shop-multiregion/dns
        terraform init
        terraform apply -var="mumbai_lb=MUMBAI_ADDRESS" -var="virginia_lb=VIRGINIA_ADDRESS"

18. It prints 4 name servers. At the company where you bought skullt.online,
    replace the current name servers with these 4. This can take a few hours
    (sometimes up to 48).
19. Open http://skullt.online (http, not https).
20. To test failover (Argo CD would otherwise restore the pods):

        argocd app set shop-mumbai --sync-policy none
        kubectl --context mumbai scale deploy frontend -n prod --replicas=0

    Wait 3-5 minutes and refresh. Virginia should answer. Then turn it back on:

        argocd app set shop-mumbai --sync-policy automated --self-heal --auto-prune

## When finished (stops the charges)
Run in this order:
0. On the server: `cd ~/skullt-shop-multiregion/dns && terraform destroy` (enter the two addresses)
1. `argocd app delete shop-mumbai` and `argocd app delete shop-virginia`
2. `kubectl --context mumbai delete svc argocd-server -n argocd`
3. On the server: `cd us && terraform destroy`
4. Jenkins: EKS job, then ECR job, with ACTION = destroy
5. On your computer: `terraform destroy` in `main_ec2`
6. Empty both S3 buckets in the console (all versions), then
   `terraform destroy` in `s3-buckets`
