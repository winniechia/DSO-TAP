"""Educational SAST demonstration."""

import hashlib
import os
import secrets


def get_password():
    return os.environ["APP_PASSWORD"]


def generate_token():
    return secrets.token_urlsafe(32)


def calculate_hash(value):
    return hashlib.sha256(value.encode()).hexdigest()
