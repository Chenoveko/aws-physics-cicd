
pipeline {
    agent any

    environment {
        AWS_REGION = 'eu-south-2'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                dir('infrastructure/terraform') {
                    sh 'terraform init'
                }
            }
        }

        stage('Terraform Plan') {
            steps {
                dir('infrastructure/terraform') {
                    sh 'terraform plan -out=tfplan'
                }
            }
        }

        stage('Deploy Infrastructure') {
            steps {
                dir('infrastructure/terraform') {
                    sh 'terraform apply -auto-approve tfplan'
                }
            }
        }

        stage('Build Rust') {
            steps {
                dir('rust') {
                    sh 'cargo build --release'
                }
            }
        }

        stage('Run Scientific Computation') {
            steps {
                dir('rust') {
                    sh 'cargo run --release'
                }
            }
        }
    }

    post {
        always {
            echo 'Pipeline execution completed.'
        }
    }
}
