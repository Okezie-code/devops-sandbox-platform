from flask import Flask, jsonify
import time
import os

app = Flask(__name__)

start_time = time.time()

@app.route("/")
def home():
    return jsonify({
        "message": "HNG Stage 5 Sandbox Environment",
        "status": "running"
    })

@app.route("/health")
def health():
    uptime = round(time.time() - start_time, 2)

    return jsonify({
        "status": "healthy",
        "uptime": uptime,
        "hostname": os.getenv("HOSTNAME")
    })

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
