from flask import Flask, request
from markupsafe import escape

app = Flask(__name__)

@app.route('/hello')
def hello():
    name = request.args.get('name', 'Mundo')
    # CORRECCIÓN XSS: Se utiliza escape() para neutralizar la entrada del usuario
    return f"<h1>Hello, {escape(name)}!</h1>"

if __name__ == '__main__':
    # CORRECCIÓN: Se deshabilita el modo debug para producción
    app.run(debug=False, host='0.0.0.0', port=5000)
