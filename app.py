from flask import Flask, request
from markupsafe import escape

app = Flask(__name__)

@app.route('/hello')
def hello():
    name = request.args.get('name', 'Mundo')
    # 1. Mitigación de XSS: Escape neutraliza scripts
    return f"<h1>Hello, {escape(name)}!</h1>"

if __name__ == '__main__':
    # 2. Mitigación de seguridad: escuchar solo en localhost y debug=False
    app.run(debug=False, host='127.0.0.1', port=5000)
