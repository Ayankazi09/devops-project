import os
from flask import Flask, jsonify

app = Flask(__name__)

APP_NAME = os.getenv("APP_NAME", "DevOps Web Application")
APP_MESSAGE = os.getenv(
    "APP_MESSAGE",
    "Welcome to our DevOps project!"
)


@app.route("/")
def home():
    return jsonify({
        "message": APP_MESSAGE,
        "application": APP_NAME,
        "status": "Running"
    })


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "application": APP_NAME
    }), 200


if __name__ == "__main__":
    host = os.getenv("APP_HOST", "127.0.0.1")
    port = int(os.getenv("APP_PORT", "5000"))

    app.run(host=host, port=port)
