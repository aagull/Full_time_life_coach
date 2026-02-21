from flask import Flask
app = Flask(__name__)

@app.route('/')
def hello():
    return "Backend Hazır, Sinyal Alındı!"

if __name__ == '__main__':
    app.run(port=5000)