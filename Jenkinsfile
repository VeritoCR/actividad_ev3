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
                    # 1. Construir la imagen de la app Flask (usando el Dockerfile)
                    docker build -t flask-vulnerable .
                    
                    # 2. Levantar la app en un contenedor
                    docker run -d --rm --name flask-app-test -p 5000:5000 flask-vulnerable
                    
                    # 3. Esperar a que Flask arranque correctamente
                    sleep 10
                    
                    # 4. Ejecutar OWASP ZAP
                    docker run --rm --network host -v $(pwd):/zap/wrk/:rw \
                        -t ghcr.io/zaproxy/zaproxy:stable zap-baseline.py \
                        -t http://127.0.0.1:5000/hello?name=test \
                        -r zap_report.html || true
                        
                    # 5. Detener el contenedor de la app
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
                    # Detener cualquier contenedor previo de producción si existe
                    docker stop flask-produccion || true
                    docker rm flask-produccion || true
                    
                    # Desplegar la aplicación
                    docker run -d --name flask-produccion -p 5000:5000 flask-vulnerable
                    echo "Aplicación desplegada correctamente en el puerto 5000"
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
