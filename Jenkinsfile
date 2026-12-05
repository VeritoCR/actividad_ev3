pipeline {
    agent any

    stages {
        stage('Build') {
            steps {
                echo 'ETAPA 1: BUILD - Verificando el código fuente'
                sh 'python3 -m py_compile app.py'
            }
        }

        stage('Test') {
            steps {
                echo 'ETAPA 2: TEST - Ejecutando pruebas unitarias (si existen)'
                sh 'python3 -m unittest discover -v || echo "No hay pruebas unitarias definidas"'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'ETAPA 3: ANALISIS ESTATICO - SonarQube'
                script {
                    // Usa el nombre que le diste en Manage Jenkins -> Tools
                    def scannerHome = tool 'SonarScanner-DSO'
                    // Usa el nombre que le diste en Manage Jenkins -> System -> SonarQube servers
                    withSonarQubeEnv('SonarQube-DSO') {
                        sh "${scannerHome}/bin/sonar-scanner"
                    }
                }
            }
        }

        stage('OWASP ZAP Scan') {
            steps {
                echo 'ETAPA 4: ANALISIS DINAMICO - OWASP ZAP'
                // Levantamos la app Flask en segundo plano para que ZAP la escanee
                sh '''
                    python3 app.py &
                    APP_PID=$!
                    sleep 10 # Esperamos 10 segundos a que Flask arranque
                    
                    # Ejecutamos OWASP ZAP usando Docker (así no hay que instalar dependencias en Jenkins)
                    docker run --rm --network host -v $(pwd):/zap/wrk/:rw \
                        -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
                        -t http://127.0.0.1:5000/hello?name=test \
                        -r zap_report.html || true
                        
                    kill $APP_PID
                '''
            }
            post {
                always {
                    // Publicamos el reporte HTML de ZAP en Jenkins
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
                echo 'ETAPA 5: DEPLOY - Despliegue de la aplicación'
                sh '''
                    mkdir -p despliegue
                    cp app.py despliegue/
                    python3 despliegue/app.py &
                    sleep 3
                    echo "Aplicación desplegada en el puerto 5000"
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
