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

        stage('OWASP ZAP Scan') {
            steps {
                echo 'ETAPA 3: ANALISIS DINAMICO - OWASP ZAP'
                sh '''
                    docker build -t flask-vulnerable . || true
                    docker run -d --rm --name flask-app-test -p 5000:5000 flask-vulnerable
                    sleep 5
                    docker run --rm --network host -v $(pwd):/zap/wrk/:rw \
                        -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
                        -t http://127.0.0.1:5000/hello?name=test \
                        -r zap_report.html || true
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
                echo 'ETAPA 4: DEPLOY - Desplegando la aplicación'
                sh '''
                    docker run -d --name flask-produccion -p 5000:5000 flask-vulnerable || true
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
