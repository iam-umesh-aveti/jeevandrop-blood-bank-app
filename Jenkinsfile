pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
               git branch: 'main', url: 'https://github.com/iam-umesh-aveti/jeevandrop-blood-bank-app.git'
            }
        }
        stage ('CQA'){
            steps{
                script{
                def scannerHome = tool 'SonarScanner';
                withSonarQubeEnv('mysonarqube') {
                sh "${scannerHome}/bin/sonar-scanner -Dsonar.projectKey=sonarproject"
                 }
                  }
        }
    }
        stage('QualityGates'){
            steps{
                waitForQualityGate abortPipeline: false, credentialsId: 'sonartoken'
            }
        }
        stage("Build Docker Imges"){
            steps{
                sh 'aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 202823104682.dkr.ecr.us-east-1.amazonaws.com'
                sh 'docker build -t 202823104682.dkr.ecr.us-east-1.amazonaws.com/jeevandropbank:app .'
                sh 'docker build -t 202823104682.dkr.ecr.us-east-1.amazonaws.com/jeevandropbank:db database'
            }
        }
        stage('push Images to ECR'){
            steps{
                sh 'docker push 202823104682.dkr.ecr.us-east-1.amazonaws.com/jeevandropbank:app '
                sh 'docker push 202823104682.dkr.ecr.us-east-1.amazonaws.com/jeevandropbank:db '
                
            }
        }
}
}
