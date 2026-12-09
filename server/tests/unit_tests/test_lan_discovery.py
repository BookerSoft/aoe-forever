import asyncio
import json
import socket

import pytest

from server.config import config
from server.lan_discovery import DISCOVERY_REQUEST, SERVICE_NAME, run_lan_discovery

pytestmark = pytest.mark.asyncio


def _free_udp_port() -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


class _Collector(asyncio.DatagramProtocol):
    def __init__(self):
        self.replies = asyncio.Queue()

    def datagram_received(self, data, addr):
        self.replies.put_nowait(data)


async def _ask(port: int, payload: bytes, timeout: float = 1.0):
    loop = asyncio.get_running_loop()
    transport, collector = await loop.create_datagram_endpoint(
        _Collector, remote_addr=("127.0.0.1", port)
    )
    try:
        transport.sendto(payload)
        return await asyncio.wait_for(collector.replies.get(), timeout)
    finally:
        transport.close()


@pytest.fixture
def discovery_config(monkeypatch):
    port = _free_udp_port()
    monkeypatch.setattr(config, "LAN_DISCOVERY_ENABLED", True)
    monkeypatch.setattr(config, "LAN_DISCOVERY_PORT", port)
    monkeypatch.setattr(config, "LAN_DISCOVERY_NAME", "test-lobby")
    return port


async def test_answers_discovery_request(discovery_config):
    transport = await run_lan_discovery(lobby_port=8001, json_port=8002)
    try:
        reply = json.loads(await _ask(discovery_config, DISCOVERY_REQUEST))
    finally:
        transport.close()

    assert reply == {
        "service": SERVICE_NAME,
        "version": 1,
        "name": "test-lobby",
        "lobby_port": 8001,
        "json_port": 8002,
    }


async def test_ignores_other_datagrams(discovery_config):
    transport = await run_lan_discovery()
    try:
        with pytest.raises(asyncio.TimeoutError):
            await _ask(discovery_config, b"hello", timeout=0.3)
    finally:
        transport.close()


async def test_disabled(monkeypatch):
    monkeypatch.setattr(config, "LAN_DISCOVERY_ENABLED", False)
    assert await run_lan_discovery() is None
