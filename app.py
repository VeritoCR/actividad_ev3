from flask import Flask, request
from markupsafe import escape

app = Flask(__name__)

# Middleware para añadir cabeceras de seguridad que ZAP pide
@app.after_request
def add_security_headers(response):
    response.headers['X-Frame-Options'] = 'SAMEORIGIN' # Anti-clickjacking
    response.headers['X-Content-Type-Options'] = 'nosniff'
    response.headers['Content-Security-Policy'] = "default-src 'self'"
    return response

@app.route('/hello')
def hello():
    name = request.args.get('name', 'Mundo')
    return f"<h1>Hello, {escape(name)}!</h1>"

if __name__ == '__main__':
    app.run(debug=False, host='127.0.0.1', port=5000)
