@Library('Shared') _
pipeline {
    agent any
    
    environment{
        SONAR_HOME = tool "Sonar"
        PATH = "/Users/divya/.local/bin:/usr/local/bin:/opt/homebrew/bin:${env.PATH}"
    }
    
    parameters {
        string(name: 'FRONTEND_DOCKER_TAG', defaultValue: '', description: 'Setting docker image for latest push')
        string(name: 'BACKEND_DOCKER_TAG', defaultValue: '', description: 'Setting docker image for latest push')
    }
    
    stages {
        stage("Validate Parameters") {
            steps {
                script {
                    if (params.FRONTEND_DOCKER_TAG == '' || params.BACKEND_DOCKER_TAG == '') {
                        error("FRONTEND_DOCKER_TAG and BACKEND_DOCKER_TAG must be provided.")
                    }
                }
            }
        }
        stage("Workspace cleanup"){
            steps{
                script{
                    cleanWs()
                }
            }
        }
        
        stage('Git: Code Checkout') {
            steps {
                script{
                    code_checkout("https://github.com/sanadivya/Wanderlust-Mega-Project.git","main")
                }
            }
        }
        
        stage("Trivy: Filesystem scan"){
            steps{
                script{
                    trivy_scan()
                }
            }
        }

        stage("OWASP: Dependency check"){
            steps{
                script{
                    owasp_dependency()
                }
            }
        }
        
        stage("SonarQube: Code Analysis"){
            steps{
                script{
                    sonarqube_analysis("Sonar","wanderlust","wanderlust")
                }
            }
        }
        
        stage("SonarQube: Code Quality Gates"){
            steps{
                script{
                    sonarqube_code_quality()
                }
            }
        }
        
        stage('Exporting environment variables') {
            parallel {
                stage("Backend env setup") {
                    steps {
                        withEnv(["PATH+AWS=/Users/divya/.local/bin"]) {
                            withCredentials([[
                                $class: 'AmazonWebServicesCredentialsBinding',
                                credentialsId: 'aws-credentials'
                            ]]) {
                                dir("Automations") {
                                    sh '''
                                        echo "Checking AWS CLI..."
                                        which aws
                                        aws --version
        
                                        if [ -n "$AWS_ACCESS_KEY_ID" ] && [ -n "$AWS_SECRET_ACCESS_KEY" ]; then
                                            echo "AWS credentials are available"
                                        else
                                            echo "ERROR: AWS credentials are missing"
                                            exit 1
                                        fi
        
                                        aws sts get-caller-identity
                                        echo "Starting frontend update script..."
                                        pwd
                                        ls -l updatebackendnew.sh
                                        bash -x updatebackendnew.sh
                                        echo "Backend update script completed."
                                    '''
                                }
                            }
                        }
                    }
                }
        
                stage("Frontend env setup") {
                    steps {
                        withEnv(["PATH+AWS=/Users/divya/.local/bin"]) {
                            withCredentials([[
                                $class: 'AmazonWebServicesCredentialsBinding',
                                credentialsId: 'aws-credentials'
                            ]]) {
                                dir("Automations") {
                                    sh '''
                                        echo "Checking AWS CLI..."
                                        which aws
                                        aws --version
        
                                        if [ -n "$AWS_ACCESS_KEY_ID" ] && [ -n "$AWS_SECRET_ACCESS_KEY" ]; then
                                            echo "AWS credentials are available"
                                        else
                                            echo "ERROR: AWS credentials are missing"
                                            exit 1
                                        fi
        
                                        aws sts get-caller-identity
        
                                       echo "Starting frontend update script..."
                                        pwd
                                        ls -l updatefrontendnew.sh
                                        bash -x updatefrontendnew.sh
                                        echo "Frontend update script completed."
                                    '''
                                }
                            }
                        }
                    }
                }
            }
        }

        
        stage("Docker: Build Images"){
            steps{
                script{
                        dir('backend'){
                            docker_build("wanderlust-backend-beta","${params.BACKEND_DOCKER_TAG}","sanadivya016")
                        }
                    
                        dir('frontend'){
                            docker_build("wanderlust-frontend-beta","${params.FRONTEND_DOCKER_TAG}","sanadivya016")
                        }
                }
            }
        }
        
        stage("Docker: Push to DockerHub"){
            steps{
                script{
                    docker_push("wanderlust-backend-beta","${params.BACKEND_DOCKER_TAG}","sanadivya016") 
                    docker_push("wanderlust-frontend-beta","${params.FRONTEND_DOCKER_TAG}","sanadivya016")
                }
            }
        }
    }
    post{
        success{
            archiveArtifacts artifacts: 'reports/*.xml', followSymlinks: false
            build job: "Wanderlust-CD", parameters: [
                string(name: 'FRONTEND_DOCKER_TAG', value: "${params.FRONTEND_DOCKER_TAG}"),
                string(name: 'BACKEND_DOCKER_TAG', value: "${params.BACKEND_DOCKER_TAG}")
            ]
        }
    }
}
