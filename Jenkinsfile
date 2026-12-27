
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'flask-ci-cd'
        IMAGE_TAG = 'jenkins'
        K8S_SERVER = 'https://192.168.49.2:8443'
    }

    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out project from GitHub...'
                sh 'pwd && ls -la'
            }
        }

        stage('Install Dependencies') {
            steps {
                sh '''
                    python3 -m venv .venv-ci
                    .venv-ci/bin/pip install --upgrade pip
                    .venv-ci/bin/pip install -r requirements.txt pytest
                '''
            }
        }

        stage('Run Unit Tests') {
            steps {
                sh '.venv-ci/bin/python -m pytest -v'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .'
            }
        }

        stage('Verify Docker Image') {
            steps {
                sh 'docker images ${IMAGE_NAME}:${IMAGE_TAG}'
            }
        }

        stage('Verify Kubernetes Access') {
            steps {
                withCredentials([
                    string(credentialsId: 'kubernetes-deployer-token', variable: 'K8S_TOKEN'),
                    file(credentialsId: 'kubernetes-ca-cert', variable: 'K8S_CA')
                ]) {
                    sh '''
                        set -e
                        set +x

                        export KUBECONFIG="$WORKSPACE/.kubeconfig"
                        trap 'rm -f "$KUBECONFIG"' EXIT

                        kubectl config set-cluster minikube \
                            --server="$K8S_SERVER" \
                            --certificate-authority="$K8S_CA" \
                            --embed-certs=true

                        kubectl config set-credentials jenkins-deployer \
                            --token="$K8S_TOKEN"

                        kubectl config set-context jenkins-context \
                            --cluster=minikube \
                            --user=jenkins-deployer \
                            --namespace=default

                        kubectl config use-context jenkins-context

                        echo "Testing Kubernetes authentication..."
                        kubectl get pods
                        kubectl get deployments
                    '''
                }
            }
        }

        stage('Load Image into Minikube') {
            steps {
                sh '''
                    set -e

                    docker save -o flask-ci-cd.tar ${IMAGE_NAME}:${IMAGE_TAG}

                    docker exec -i minikube ctr -n k8s.io images import - < flask-ci-cd.tar

                    rm -f flask-ci-cd.tar

                    docker exec minikube ctr -n k8s.io images ls | grep flask-ci-cd
                '''
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                withCredentials([
                    string(credentialsId: 'kubernetes-deployer-token', variable: 'K8S_TOKEN'),
                    file(credentialsId: 'kubernetes-ca-cert', variable: 'K8S_CA')
                ]) {
                    sh '''
                        set -e
                        set +x

                        export KUBECONFIG="$WORKSPACE/.kubeconfig"
                        trap 'rm -f "$KUBECONFIG"' EXIT

                        kubectl config set-cluster minikube \
                            --server="$K8S_SERVER" \
                            --certificate-authority="$K8S_CA" \
                            --embed-certs=true

                        kubectl config set-credentials jenkins-deployer \
                            --token="$K8S_TOKEN"

                        kubectl config set-context jenkins-context \
                            --cluster=minikube \
                            --user=jenkins-deployer \
                            --namespace=default

                        kubectl config use-context jenkins-context

                        kubectl apply -f kubernetes/deployment.yaml
                        kubectl apply -f kubernetes/service.yaml

                        kubectl rollout status deployment/flask-app --timeout=120s

                        kubectl get pods -l app=flask-app
                        kubectl get services
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CI/CD pipeline completed successfully!'
        }
        failure {
            echo 'CI/CD pipeline failed. Check the stage logs.'
        }
    }
}
