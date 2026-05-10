from flask import Flask, request, jsonify
import subprocess
import os
import json
from glob import glob

app = Flask(__name__)


@app.route("/")
def home():
    return jsonify({
        "message": "DevOps Sandbox Control API"
    })


# CREATE ENVIRONMENT
@app.route("/envs", methods=["POST"])
def create_env():

    data = request.json

    name = data.get("name")
    ttl = data.get("ttl", 30)

    if not name:
        return jsonify({
            "error": "name is required"
        }), 400

    result = subprocess.run(
        [
            "./platform/create_env.sh",
            name,
            str(ttl)
        ],
        capture_output=True,
        text=True
    )

    return jsonify({
        "output": result.stdout
    })


# LIST ENVIRONMENTS
@app.route("/envs", methods=["GET"])
def list_envs():

    envs = []

    for file in glob("envs/*.json"):

        with open(file) as f:
            data = json.load(f)

            envs.append(data)

    return jsonify(envs)


# DESTROY ENVIRONMENT
@app.route("/envs/<env_id>", methods=["DELETE"])
def destroy_env(env_id):

    result = subprocess.run(
        [
            "./platform/destroy_env.sh",
            env_id
        ],
        capture_output=True,
        text=True
    )

    return jsonify({
        "output": result.stdout
    })


# GET APP LOGS
@app.route("/envs/<env_id>/logs", methods=["GET"])
def get_logs(env_id):

    log_file = f"logs/{env_id}/app.log"

    if not os.path.exists(log_file):

        return jsonify({
            "error": "log file not found"
        }), 404

    with open(log_file) as f:

        lines = f.readlines()

    return jsonify({
        "logs": lines[-100:]
    })


# GET HEALTH LOGS
@app.route("/envs/<env_id>/health", methods=["GET"])
def get_health(env_id):

    log_file = f"logs/{env_id}/health.log"

    if not os.path.exists(log_file):

        return jsonify({
            "error": "health log not found"
        }), 404

    with open(log_file) as f:

        lines = f.readlines()

    return jsonify({
        "health": lines[-10:]
    })


# SIMULATE OUTAGE
@app.route("/envs/<env_id>/outage", methods=["POST"])
def outage(env_id):

    data = request.json

    mode = data.get("mode")

    if not mode:

        return jsonify({
            "error": "mode is required"
        }), 400

    result = subprocess.run(
        [
            "./platform/simulate_outage.sh",
            "--env",
            env_id,
            "--mode",
            mode
        ],
        capture_output=True,
        text=True
    )

    return jsonify({
        "output": result.stdout
    })


if __name__ == "__main__":

    app.run(
        host="0.0.0.0",
        port=5000
    )
