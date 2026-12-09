"""
LAN discovery: lets clients on the same network find this lobby server.

A client broadcasts the datagram ``AOEF_DISCOVER`` to UDP port ``LAN_DISCOVERY_PORT``
(8003 by default). The server answers the sender with one JSON datagram:

    {"service": "aoe-forever-lobby", "version": 1, "name": "<host name>",
     "lobby_port": 8001, "json_port": 8002}

The client connects to the address the reply came from. Nothing else is accepted,
and replies are only sent to the address that asked.
"""

import asyncio
import json
import logging
import socket
from typing import Optional

from .config import config

DISCOVERY_REQUEST = b"AOEF_DISCOVER"
SERVICE_NAME = "aoe-forever-lobby"
PROTOCOL_VERSION = 1

logger = logging.getLogger(__name__)


def build_reply(name: str, lobby_port: int, json_port: int) -> bytes:
    return json.dumps({
        "service": SERVICE_NAME,
        "version": PROTOCOL_VERSION,
        "name": name,
        "lobby_port": lobby_port,
        "json_port": json_port,
    }).encode()


class LanDiscoveryProtocol(asyncio.DatagramProtocol):
    def __init__(self, reply: bytes):
        self.reply = reply
        self.transport: Optional[asyncio.DatagramTransport] = None

    def connection_made(self, transport):
        self.transport = transport

    def datagram_received(self, data, addr):
        if data.strip() != DISCOVERY_REQUEST:
            return
        logger.debug("LAN discovery request from %s", addr)
        self.transport.sendto(self.reply, addr)


async def run_lan_discovery(
    lobby_port: int = 8001,
    json_port: int = 8002,
) -> Optional[asyncio.DatagramTransport]:
    """Start answering discovery broadcasts. Returns the transport, or None when disabled."""
    if not config.LAN_DISCOVERY_ENABLED:
        logger.info("LAN discovery disabled")
        return None

    name = config.LAN_DISCOVERY_NAME or socket.gethostname()
    port = int(config.LAN_DISCOVERY_PORT)
    loop = asyncio.get_running_loop()
    transport, _ = await loop.create_datagram_endpoint(
        lambda: LanDiscoveryProtocol(build_reply(name, lobby_port, json_port)),
        local_addr=("0.0.0.0", port),
        allow_broadcast=True,
    )
    logger.info("LAN discovery answering on UDP %d as %r", port, name)
    return transport
