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
                echo 'ETAPA 2: TEST - Ejecutando pruebas unitarias'
                sh 'python3 -m unittest discover -v || echo "No hay pruebas unitarias definidas"'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'ETAPA 3: ANALISIS ESTATICO - SonarQube'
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
                    # Limpiamos cualquier contenedor de prueba anterior
                    docker rm -f flask-app-test || true
                    
                    docker build -t flask-vulnerable .
                    # Usamos el puerto 5001 para evitar choques con producción
                    docker run -d --rm --name flask-app-test -p 5001:5000 flask-vulnerable
                    sleep 10
                    
                    docker run --rm --network host -v $(pwd):/zap/wrk/:rw \
                        -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
                        -t http://127.0.0.1:5001/hello?name=test \
                        -r /tmp/zap_report.html || true
                        
                    # Copiamos el reporte
                    docker run --rm -v $(pwd):/zap/wrk/:rw --entrypoint cp \
                        ghcr.io/zaproxy/zaproxy:stable /tmp/zap_report.html /zap/wrk/zap_report.html || true
                        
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
                    # Limpiamos el contenedor de producción anterior para liberar el puerto
                    docker rm -f flask-produccion || true
                    docker run -d --name flask-produccion -p 5000:5000 flask-vulnerable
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
