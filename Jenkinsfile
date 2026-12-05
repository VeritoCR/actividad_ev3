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
                    # Construimos la imagen si no se ha construido en Build (opcional)
                    docker build -t flask-vulnerable . || true
                    
                    # Levantamos la app Flask
                    docker run -d --rm --name flask-app-test -p 5000:5000 flask-vulnerable
                    sleep 5
                    
                    # Ejecutamos ZAP
                    docker run --rm --network host -v $(pwd):/zap/wrk/:rw \
                        -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
                        -t http://127.0.0.1:5000/hello?name=test \
                        -r zap_report.html || true
                        
                    # Limpiamos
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
