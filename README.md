# JeevanDrop

JeevanDrop is a blood donation web app. People can sign up, log in, register as blood donors and search for donors by blood group and city. It also has small health tools: a BMI calculator, a weight converter, a calorie calculator and a map of donation centres.

Built with PHP, Apache and MySQL, and deployed on Kubernetes (AWS EKS).

## Repositories

| Repository | What it holds |
|------------|---------------|
| [jeevandrop-blood-bank-app](https://github.com/iam-umesh-aveti/jeevandrop-blood-bank-app) | Website code, Dockerfile and Jenkinsfile |
| [jeevandrop-blood-bank-gitops](https://github.com/iam-umesh-aveti/jeevandrop-blood-bank-gitops) | Kubernetes manifests, Argo CD file and Terraform |

### Quick links

- [Terraform (EKS cluster)](https://github.com/iam-umesh-aveti/jeevandrop-blood-bank-gitops/tree/main/terraform)
- [Argo CD application](https://github.com/iam-umesh-aveti/jeevandrop-blood-bank-gitops/tree/main/argocd)
- [Kubernetes manifests](https://github.com/iam-umesh-aveti/jeevandrop-blood-bank-gitops)

## Features

- Sign up and log in, with a logout button
- Donate blood: register your availability
- Find donor: search and view available donors
- BMI calculator, weight converter, calorie calculator
- Map of blood donation centres

## Project structure

    index.php            Login page
    index.html           Home page
    signup.php           Create an account
    donate-blood.php     Register as a donor
    find-donor.php       Search donors
    logout.php           End the session
    config.php           Database connection
    theme.css            Site-wide look and feel
    database/            MySQL image and starting data
    Dockerfile           Builds the web app image
    Jenkinsfile          CI pipeline

## How it is built and deployed

1. Code is pushed to this repository.
2. Jenkins checks out the code, runs a SonarQube scan, then builds Docker images and pushes them to Amazon ECR.
3. Argo CD watches the gitops repository and deploys the Kubernetes manifests to the cluster.
4. The app is reached through an ingress and a load balancer.

Related repositories:

- jeevandrop-blood-bank-app (this repo): application code and Jenkinsfile
- jeevandrop-blood-bank-gitops: Kubernetes manifests, Argo CD file and Terraform

## Run locally with Docker

    docker build -t jeevandrop:app .
    docker build -t jeevandrop:db ./database

Run the database container first, then the app container, and open the app in your browser. Use the settings in `compose.yml` if you prefer Docker Compose.


# Part 1: CI server setup (Jenkins, Docker, Git, SonarQube)

Use one Amazon Linux 2023 server (EC2). Recommended size: t3.large (2 vCPU, 8 GB RAM) or bigger, because Jenkins and SonarQube run together.

Run every command below by copy and paste.

## Step 0: Open the ports

In the server's security group, allow these inbound ports **from your own IP only**. Do not open them to 0.0.0.0/0.

| Port | Used for |
|------|----------|
| 22   | SSH      |
| 8080 | Jenkins  |
| 9000 | SonarQube |

## Step 1: Update the server and install Git, Docker and Java

    sudo dnf update -y
    sudo dnf install -y git docker java-21-amazon-corretto

## Step 2: Start Docker

    sudo systemctl start docker && systemctl status docker
    sudo usermod -aG docker ec2-user
    docker --version
    git --version

## Step 3: Install Jenkins
### consider updated repo from official jenkins

    sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
    sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
    sudo dnf install -y jenkins
    sudo systemctl enable --now jenkins
    sudo systemctl status jenkins

Let Jenkins use Docker, then restart it:

    sudo usermod -aG docker jenkins
    sudo systemctl restart jenkins

## Step 4: Get the Jenkins admin password

    sudo cat /var/lib/jenkins/secrets/initialAdminPassword

1. Open `http://<SERVER-PUBLIC-IP>:8080` in your browser.
2. Paste the password from the command above.
3. Click **Install suggested plugins**.
4. Create your admin user.

## Step 5: Install the Jenkins plugins

Go to **Manage Jenkins -> Plugins -> Available plugins**, install these and restart Jenkins:

- SonarQube Scanner
- Pipeline (usually installed already)
- Git (usually installed already)

## Step 6: Run SonarQube

Then start it:

    docker run -d --name sonarqube --restart unless-stopped -p 9000:9000 sonarqube:lts-community

Wait about two minutes, then open `http://<SERVER-PUBLIC-IP>:9000`.

- Default login: `admin` / `admin`
- SonarQube asks you to change the password. Do it now.

Check it started:

    docker logs -f sonarqube

Press Ctrl+C to stop reading the logs. The line "SonarQube is operational" means it is ready.

## Step 7: Create a SonarQube token

1. In SonarQube, click your user icon -> **My Account -> Security**.
2. Under **Generate Tokens**, enter a name (for example `jenkins`), click **Generate**.
3. Copy the token now. It is shown only once. Never put it in Git.

## Step 8: Connect Jenkins to SonarQube

1. **Manage Jenkins -> Credentials -> System -> Global credentials -> Add Credentials**
   - Kind: **Secret text**
   - Secret: the token from Step 7
   - ID: `sonartoken`
2. **Manage Jenkins -> System -> SonarQube servers -> Add SonarQube**
   - Name: `mysonarqube`
   - Server URL: `http://<SERVER-PRIVATE-IP>:9000`
   - Server authentication token: select `sonartoken`
   - Click **Save**.
3. **Manage Jenkins -> Tools -> SonarQube Scanner installations -> Add**
   - Name: `SonarScanner`
   - Tick **Install automatically**, then **Save**.

## Step 9: Create the SonarQube webhook (needed for the quality gate)

Without this, the pipeline stage `waitForQualityGate` waits forever.

1. In SonarQube, go to **Administration -> Configuration -> Webhooks -> Create**.
2. Fill in:
   - Name: `jenkins`
   - URL: `http://<SERVER-PRIVATE-IP>:8080/sonarqube-webhook/`
   - Secret: leave empty for practice
3. Click **Create**.

Keep the slash at the end of the URL.

If Jenkins and SonarQube run on the same server, you can use `http://localhost:8080/sonarqube-webhook/` only if SonarQube runs outside Docker. Because SonarQube runs in Docker here, use the server's private IP.

## Step 10: Check everything

    docker ps
    sudo systemctl is-active jenkins

You should see the `sonarqube` container running and Jenkins `active`.

## Security notes

- Keep ports 8080 and 9000 limited to your IP.
- Change the default SonarQube password.
- Never commit tokens, passwords or access keys to Git.
- Stop the server when you are not using it, to save cost.
## Security notes

- This is a learning project. Do not use real personal data.
- Change the default database password before any real use.
- Never commit passwords, access keys or tokens.

