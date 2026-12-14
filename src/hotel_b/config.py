"""Endpoints for the HTTP server and the simulated task receiver."""

import configparser
import re
from ipaddress import ip_address
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[2]
CONFIG_PATH = PROJECT_ROOT / "config" / "config.ini"


def endpoint(section: str) -> tuple[str, int]:
    config = configparser.ConfigParser(interpolation=None)
    try:
        with CONFIG_PATH.open(encoding="utf-8-sig") as stream:
            config.read_file(stream)
        host = config.get(section, "host")
        port = config.getint(section, "port")
    except (OSError, UnicodeError, configparser.Error, ValueError) as exc:
        raise ValueError(f"Check {CONFIG_PATH} [{section}] host and port ({type(exc).__name__}).") from None

    if not 1 <= port <= 65535:
        raise ValueError(f"[{section}] port must be between 1 and 65535.")
    if "%" in host:
        raise ValueError(f"[{section}] host must not include a zone identifier.")
    try:
        host = str(ip_address(host))
    except ValueError:
        labels = host.removesuffix(".").split(".")
        if len(host) > 254 or re.fullmatch(r"[0-9.]+", host) or not all(
            re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?", label)
            for label in labels
        ):
            raise ValueError(f"[{section}] host must be a bare IP address or hostname.") from None
    if section == "receiver" and host in ("0.0.0.0", "::"):
        raise ValueError("[receiver] host must be a specific server address.")
    return host, port


def local_url() -> str:
    host, port = endpoint("server")
    host = {"0.0.0.0": "127.0.0.1", "::": "::1"}.get(host, host)
    if ":" in host:
        host = f"[{host}]"
    return f"http://{host}:{port}"
