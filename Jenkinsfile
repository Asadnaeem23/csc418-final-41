pipeline {
    agent any

    environment {
        IMAGE_NAME = 'shopcalc-41'
        CONTAINER_NAME = 'shopcalc-41'
        APP_PORT = '8041'
        REG_NO = 'FA23-BSE-041'
    }

    triggers {
        // Poll GitHub every 2 minutes for new commits on main
        pollSCM('H/2 * * * *')
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        stage('Docker Image Build') {
            steps {
                sh "docker build -t ${IMAGE_NAME}:${BUILD_NUMBER} -t ${IMAGE_NAME}:latest ."
            }
        }

        stage('Approve') {
            steps {
                timeout(time: 10, unit: 'MINUTES') {
                    input message: "Deploy ${IMAGE_NAME}:${BUILD_NUMBER} to host port ${APP_PORT}?",
                          ok: 'Deploy'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh """
                    docker rm -f ${CONTAINER_NAME} || true
                    docker run -d \
                      --name ${CONTAINER_NAME} \
                      --restart unless-stopped \
                      -e REG_NO=${REG_NO} \
                      -p ${APP_PORT}:8080 \
                      ${IMAGE_NAME}:${BUILD_NUMBER}
                """
            }
        }

        stage('Smoke Test') {
            steps {
                sh """
                    # Wait briefly for the Java HTTP server to accept connections
                    ready=0
                    for i in \$(seq 1 15); do
                        if curl -sf http://127.0.0.1:${APP_PORT}/health > /dev/null; then
                            ready=1
                            break
                        fi
                        sleep 1
                    done
                    if [ "\$ready" -ne 1 ]; then
                        echo "FAIL: /health did not become ready on port ${APP_PORT}"
                        exit 1
                    fi

                    # Verify personal formula score(x) = 7*x + 2 for two different inputs
                    val1=\$(curl -sf http://127.0.0.1:${APP_PORT}/score?x=5 | tr -d '\\r\\n')
                    val2=\$(curl -sf http://127.0.0.1:${APP_PORT}/score?x=0 | tr -d '\\r\\n')
                    echo "score(5) returned: \$val1 (expected 37)"
                    echo "score(0) returned: \$val2 (expected 2)"

                    if [ "\$val1" != "37" ]; then
                        echo "FAIL: expected score(5)=37, got '\$val1'"
                        exit 1
                    fi
                    if [ "\$val2" != "2" ]; then
                        echo "FAIL: expected score(0)=2, got '\$val2'"
                        exit 1
                    fi
                    echo "Smoke test PASSED for both inputs!"
                """
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${IMAGE_NAME}:${BUILD_NUMBER} built, deployed, and passed smoke tests on port ${APP_PORT}."
        }
        failure {
            echo "FAILURE: Pipeline build #${BUILD_NUMBER} failed. Check the stage logs above; if failure occurred before Deploy, the previous running container was not replaced."
        }
        always {
            sh 'docker image prune -f || true'
        }
    }
}
