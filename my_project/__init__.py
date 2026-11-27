import os
import yaml
from flask import Flask
from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()

def create_app():
    app = Flask(__name__)
    app.json.ensure_ascii = False

    config_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'config', 'app.yml')
    with open(config_path, 'r', encoding='utf-8') as f:
        config_data = yaml.safe_load(f)

    app.config.update(config_data)
    db.init_app(app)

    from my_project.auth.route.routes import api_bp
    app.register_blueprint(api_bp, url_prefix='/api')

    return app
