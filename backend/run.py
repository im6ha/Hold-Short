import os

from hold_short_api import create_app

app = create_app()

if __name__ == "__main__":
    # 0.0.0.0 lets the Android emulator (10.0.2.2) and real devices reach it.
    # Development server only - use gunicorn/uwsgi behind HTTPS in production.
    app.run(
        host=os.environ.get("HOST", "0.0.0.0"),
        port=int(os.environ.get("PORT", 5000)),
        debug=os.environ.get("FLASK_DEBUG") == "1",
    )
