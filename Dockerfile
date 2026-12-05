pipeline {
    agent any

    stages {
        stage('Build') {
            steps {
                echo 'ETAPA 1: BUILD - Construyendo imagen Docker'
                sh 'docker build -t flask-vulnerable .'
            }
        }

        stage('Test') {
            steps {
                echo 'ETAPA 2: TEST - Verificando sintaxis dentro del contenedor'
                sh 'docker run --rm flask-vulnerable python -m py_compile app.py'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'ETAPA 3: ANALISIS ESTATICO - SonarQube'
                // Si no tienes SonarQube corriendo aún, puedes comentar esta etapa temporalmente
                script {
                    def scannerHome = tool 'SonarScanner-DSO'
                    withSonarQubeEnv('SonarQube-DSO') {
                        sh "${scannerHome}/bin/sonar-scanner"
                    }
                }
            }
        }

        stage('OWASP ZAP Scan') {
            steps {
                echo 'ETAPA 4: ANALISIS DINAMICO - OWASP ZAP'
                sh '''
                    # Levantar el contenedor de la app en la red
                    docker run -d --rm --name flask-app-test -p 5000:5000 flask-vulnerable
                    sleep 5 # Esperar a que Flask arranque
                    
                    # Ejecutar ZAP apuntando a la app
                    docker run --rm --network host -v $(pwd):/zap/wrk/:rw \
                        -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
                        -t http://127.0.0.1:5000/hello?name=test \
                        -r zap_report.html || true
                        
                    # Detener y limpiar el contenedor de la app
                    docker stop flask-app-test || true
                '''
            }
            post {
                always {
                    publishHTML(target: [
                        allowMissing: false,
                        alwaysLinkToLastBuild: true,
                        keepAll: true,
                        reportDir: '.',
                        reportFiles: 'zap_report.html',
                        reportName: 'Reporte de OWASP ZAP'
                    ])
                }
            }
        }

        stage('Deploy') {
            steps {
                echo 'ETAPA 5: DEPLOY - Desplegando la aplicación'
                sh '''
                    docker run -d --name flask-produccion -p 5000:5000 flask-vulnerable || true
                    echo "Aplicación desplegada"
                '''
            }
        }
    }

    post {
        success {
            echo 'PIPELINE COMPLETADO CORRECTAMENTE'
        }
        failure {
            echo 'ERROR EN LA EJECUCION DEL PIPELINE'
        }
    }
}
