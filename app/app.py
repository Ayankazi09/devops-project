
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def home():
    return jsonify({
        "message": "Welcome to our DevOps project!",
        "application": "DevOps Web Application",
        "status": "Running"
    })


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "application": "DevOps Web Application"
    }), 200


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000)
