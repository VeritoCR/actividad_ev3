from flask import Flask, request

app = Flask(__name__)

@app.route('/hello')
def hello():
    name = request.args.get('name', 'Mundo')
    # VULNERABILIDAD XSS REFLEJADO: No se escapa la entrada del usuario
    return f"<h1>Hello, {name}!</h1>"

if __name__ == '__main__':
    # VULNERABILIDAD: debug=True expuesto en producción
    app.run(debug=True, host='0.0.0.0', port=5000)
