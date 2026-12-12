import threading
import time
from collections import defaultdict, deque
from functools import wraps

from flask import current_app, request

from .errors import ApiError


class RateLimiter:
    """Sliding-window limiter kept in process memory (per client IP).

    Good enough for one server process. Behind several workers/instances use
    a shared store (e.g. Redis via Flask-Limiter) instead.
    """

    def __init__(self) -> None:
        self._hits: dict[str, deque] = defaultdict(deque)
        self._lock = threading.Lock()

    def allow(self, key: str, limit: int, window_seconds: float) -> bool:
        now = time.monotonic()
        with self._lock:
            hits = self._hits[key]
            while hits and now - hits[0] > window_seconds:
                hits.popleft()
            if len(hits) >= limit:
                return False
            hits.append(now)
            return True

    def reset(self) -> None:
        with self._lock:
            self._hits.clear()


def rate_limit(config_key: str, scope: str, window_seconds: float = 60):
    """Limit a route to `app.config[config_key]` calls per window and IP."""

    def decorator(view):
        @wraps(view)
        def wrapper(*args, **kwargs):
            if current_app.config.get("RATELIMIT_ENABLED", True):
                limiter: RateLimiter = current_app.extensions["rate_limiter"]
                limit = current_app.config[config_key]
                if not limiter.allow(f"{scope}:{request.remote_addr}", limit, window_seconds):
                    raise ApiError(
                        429,
                        "rate_limited",
                        "Too many attempts. Please wait a moment and try again.",
                    )
            return view(*args, **kwargs)

        return wrapper

    return decorator
