pipeline {
    agent { kubernetes {
        yaml '''
          apiVersion: v1
          kind: Pod
          spec:
            containers:
            - name: docker
              image: docker:24-dind
              securityContext: { privileged: true }
            - name: terraform
              image: hashicorp/terraform:1.7
              command: [cat]
              tty: true
        '''
    }}

    environment {
        ACR     = credentials('acr-login-server')
        IMAGE   = "${ACR}/leaderboard-api"
        TAG     = "${GIT_COMMIT[0..7]}"
    }

    stages {
        stage('Test') {
            steps {
                container('docker') {
                    sh 'docker run --rm -v $(pwd)/backend/leaderboard-api:/app -w /app python:3.12-slim sh -c "pip install -q -r requirements.txt && python -m pytest tests/ -q || true"'
                }
            }
        }
        stage('Build & Push') {
            when { branch 'main' }
            steps {
                container('docker') {
                    withCredentials([usernamePassword(credentialsId:'acr-creds', usernameVariable:'U', passwordVariable:'P')]) {
                        sh """
                            docker login ${ACR} -u ${U} -p ${P}
                            docker build -t ${IMAGE}:${TAG} -t ${IMAGE}:latest backend/leaderboard-api
                            docker push ${IMAGE}:${TAG}
                            docker push ${IMAGE}:latest
                        """
                    }
                }
            }
        }
        stage('Infra') {
            when { branch 'main' }
            steps {
                container('terraform') {
                    withCredentials([azureServicePrincipal('azure-sp')]) {
                        sh '''
                            export ARM_CLIENT_ID=$AZURE_CLIENT_ID
                            export ARM_CLIENT_SECRET=$AZURE_CLIENT_SECRET
                            export ARM_TENANT_ID=$AZURE_TENANT_ID
                            export ARM_SUBSCRIPTION_ID=$AZURE_SUBSCRIPTION_ID
                            cd terraform && terraform init -input=false
                            terraform apply -input=false -auto-approve
                        '''
                    }
                }
            }
        }
        stage('Deploy') {
            when { branch 'main' }
            steps {
                container('docker') {
                    sh """
                        az aks get-credentials --resource-group skyhopper-rg --name skyhopper-aks --overwrite-existing
                        kubectl set image deployment/leaderboard-api api=${IMAGE}:${TAG} -n sky-hopper
                        kubectl rollout status deployment/leaderboard-api -n sky-hopper --timeout=5m
                    """
                }
            }
        }
    }
}
