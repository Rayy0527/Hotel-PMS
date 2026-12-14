import uvicorn

from .app import create_app
from .config import endpoint


if __name__ == "__main__":
    try:
        host, port = endpoint("server")
    except ValueError as exc:
        raise SystemExit(str(exc)) from None
    uvicorn.run(create_app(), host=host, port=port, access_log=False)
