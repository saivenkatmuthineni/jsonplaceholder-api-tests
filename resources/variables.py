"""
Robot Framework variable file.

Loads configuration from a .env file (via python-dotenv) so that environment
values (base URL, timeouts, etc.) are never hard-coded into the test suites.
Import this as a Variables file, e.g.:

    *** Settings ***
    Variables    ../resources/variables.py

To point tests at a different environment, either edit .env or export the
same variable names in the shell/CI before running Robot Framework -
real environment variables always take precedence over the .env file.
"""
import os
from pathlib import Path

from dotenv import load_dotenv

# Load .env from the project root regardless of the current working directory.
PROJECT_ROOT = Path(__file__).resolve().parent.parent
load_dotenv(dotenv_path=PROJECT_ROOT / ".env")

BASE_URL = os.getenv("BASE_URL", "https://jsonplaceholder.typicode.com")
REQUEST_TIMEOUT = int(os.getenv("REQUEST_TIMEOUT", "10"))
SESSION_ALIAS = "api_session"
