from flask import Flask, jsonify
import os
import socket
import datetime

app = Flask(__name__)

APP_ENV = os.environ.get("APP_ENV", "production")
APP_VERSION = os.environ.get("APP_VERSION", "1.0.0")

@app.route("/")
def home():
    return jsonify({
        "service": "Enterprise DevOps API",
        "status": "running",
        "environment": APP_ENV,
        "version": APP_VERSION,
        "container_host": socket.gethostname(),
        "timestamp": datetime.datetime.utcnow().isoformat() + "Z"
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8000)))
