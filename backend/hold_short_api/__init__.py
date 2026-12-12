import os
import secrets

from flask import Flask, jsonify

from . import auth, db, errors, incidents, notifications, progress, seeds
from .config import Config
from .google import GoogleVerifier
from .rate_limit import RateLimiter

MIN_SECRET_KEY_LENGTH = 32


def create_app(test_config: dict | None = None) -> Flask:
    app = Flask(__name__, instance_relative_config=True)
    app.config.from_object(Config)
    if test_config:
        app.config.update(test_config)

    secret = app.config.get("SECRET_KEY")
    if not secret:
        app.config["SECRET_KEY"] = secrets.token_hex(32)
        app.logger.warning(
            "SECRET_KEY is not set: using a random key. Tokens stop working "
            "when the server restarts. Set SECRET_KEY in production."
        )
    elif len(secret) < MIN_SECRET_KEY_LENGTH:
        raise RuntimeError(
            f"SECRET_KEY must be at least {MIN_SECRET_KEY_LENGTH} characters long "
            "(generate one with: python -c \"import secrets; print(secrets.token_hex(32))\")."
        )

    os.makedirs(app.instance_path, exist_ok=True)
    app.extensions["rate_limiter"] = RateLimiter()
    app.extensions["google_verifier"] = GoogleVerifier(app.config["GOOGLE_CLIENT_IDS"])

    db.init_app(app)
    errors.register_error_handlers(app)
    app.register_blueprint(auth.bp)
    app.register_blueprint(incidents.bp)
    app.register_blueprint(progress.bp)
    app.cli.add_command(seeds.seed_demo_users_command)
    app.cli.add_command(notifications.send_learning_reminders_command)

    @app.get("/api/health")
    def health():
        return jsonify(status="ok")

    with app.app_context():
        db.init_db()

    return app
