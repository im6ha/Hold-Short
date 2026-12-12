import re

EMAIL_PATTERN = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")

EMAIL_MAX = 254
PASSWORD_MIN = 8
PASSWORD_MAX = 128
NICKNAME_MIN = 2
NICKNAME_MAX = 30


def normalize_email(value: str) -> str:
    return value.strip().lower()


def _email_error(value) -> str | None:
    if not isinstance(value, str) or not value.strip():
        return "Email is required."
    email = value.strip()
    if len(email) > EMAIL_MAX or not EMAIL_PATTERN.match(email):
        return "Please enter a valid email address."
    return None


def _password_error(value) -> str | None:
    if not isinstance(value, str) or not value:
        return "Password is required."
    if len(value) < PASSWORD_MIN:
        return f"Password must be at least {PASSWORD_MIN} characters."
    if len(value) > PASSWORD_MAX:
        return f"Password must be at most {PASSWORD_MAX} characters."
    return None


def _nickname_error(value) -> str | None:
    if not isinstance(value, str) or not value.strip():
        return "Nickname is required."
    nickname = value.strip()
    if len(nickname) < NICKNAME_MIN:
        return f"Nickname must be at least {NICKNAME_MIN} characters."
    if len(nickname) > NICKNAME_MAX:
        return f"Nickname must be at most {NICKNAME_MAX} characters."
    if not nickname.isprintable():
        return "Nickname contains invalid characters."
    return None


def validate_registration(data: dict) -> tuple[dict, dict]:
    """Returns (clean values, {field: message})."""
    errors = {}
    for field, check in (
        ("email", _email_error),
        ("password", _password_error),
        ("nickname", _nickname_error),
    ):
        message = check(data.get(field))
        if message:
            errors[field] = message
    if errors:
        return {}, errors
    return (
        {
            "email": normalize_email(data["email"]),
            "password": data["password"],
            "nickname": data["nickname"].strip(),
        },
        {},
    )


def validate_login(data: dict) -> tuple[dict, dict]:
    """Login only checks presence/shape; credentials are verified afterwards."""
    errors = {}
    email = data.get("email")
    password = data.get("password")
    if not isinstance(email, str) or not email.strip():
        errors["email"] = "Email is required."
    if not isinstance(password, str) or not password:
        errors["password"] = "Password is required."
    if errors:
        return {}, errors
    return {"email": normalize_email(email), "password": password}, {}
