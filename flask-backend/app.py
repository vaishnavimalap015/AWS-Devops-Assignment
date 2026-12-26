
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({"message": "Flask Backend is running successfully!", "status": "success"})

@app.route("/api")
def api():
    return jsonify({"project": "AWS DevOps Assignment 6", "backend": "Flask", "status": "Working"})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
