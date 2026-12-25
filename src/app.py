from flask import Flask
from routes.jira_routes import jira_bp

app = Flask(__name__)

app.register_blueprint(jira_bp)


if __name__ == "__main__":
    app.run(debug=True)