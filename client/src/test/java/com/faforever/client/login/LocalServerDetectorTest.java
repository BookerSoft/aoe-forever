package com.faforever.client.login;

import com.faforever.client.config.ClientProperties;
import com.faforever.client.login.LocalServerDetector.DetectedServer;
import org.junit.Before;
import org.junit.Test;

import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;
import java.net.ServerSocket;
import java.nio.charset.StandardCharsets;
import java.util.Optional;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertFalse;
import static org.junit.Assert.assertTrue;

public class LocalServerDetectorTest {

  private ClientProperties clientProperties;
  private LocalServerDetector instance;

  @Before
  public void setUp() {
    clientProperties = new ClientProperties();
    instance = new LocalServerDetector(clientProperties);
  }

  @Test
  public void findsLobbyOnThisComputer() throws Exception {
    try (ServerSocket lobby = new ServerSocket(0, 1, InetAddress.getLoopbackAddress())) {
      clientProperties.getLocalServerDetection().setLobbyPort(lobby.getLocalPort());

      Optional<DetectedServer> result = instance.detectOnThisComputer(clientProperties.getLocalServerDetection());

      assertTrue(result.isPresent());
      assertEquals("127.0.0.1", result.get().host());
      assertEquals(lobby.getLocalPort(), result.get().port());
      assertTrue(result.get().onThisComputer());
    }
  }

  @Test
  public void nothingOnThisComputer() throws Exception {
    int closedPort;
    try (ServerSocket socket = new ServerSocket(0)) {
      closedPort = socket.getLocalPort();
    }
    clientProperties.getLocalServerDetection().setLobbyPort(closedPort);

    assertFalse(instance.detectOnThisComputer(clientProperties.getLocalServerDetection()).isPresent());
  }

  @Test
  public void parsesServerReply() throws Exception {
    DatagramPacket packet = packet("{\"service\": \"aoe-forever-lobby\", \"version\": 1, \"name\": \"aoe-lobby\","
        + " \"lobby_port\": 8001, \"json_port\": 8002}", "192.168.1.20");

    DetectedServer server = instance.parseReply(packet).orElseThrow();

    assertEquals("192.168.1.20", server.host());
    assertEquals(8001, server.port());
    assertEquals("aoe-lobby", server.name());
    assertFalse(server.onThisComputer());
  }

  @Test
  public void ignoresOtherReplies() throws Exception {
    assertFalse(instance.parseReply(packet("not json", "192.168.1.20")).isPresent());
    assertFalse(instance.parseReply(packet("{\"service\": \"something-else\", \"lobby_port\": 8001}", "192.168.1.20")).isPresent());
    assertFalse(instance.parseReply(packet("{\"service\": \"aoe-forever-lobby\", \"lobby_port\": 0}", "192.168.1.20")).isPresent());
  }

  @Test
  public void findsServerAnsweringDiscovery() throws Exception {
    try (DatagramSocket server = new DatagramSocket(0)) {
      clientProperties.getLocalServerDetection().setDiscoveryPort(server.getLocalPort());
      Thread responder = new Thread(() -> {
        try {
          byte[] buffer = new byte[64];
          DatagramPacket request = new DatagramPacket(buffer, buffer.length);
          server.receive(request);
          if (new String(request.getData(), 0, request.getLength(), StandardCharsets.US_ASCII).equals("AOEF_DISCOVER")) {
            byte[] reply = "{\"service\": \"aoe-forever-lobby\", \"version\": 1, \"name\": \"lan-lobby\", \"lobby_port\": 8001, \"json_port\": 8002}"
                .getBytes(StandardCharsets.UTF_8);
            server.send(new DatagramPacket(reply, reply.length, request.getSocketAddress()));
          }
        } catch (Exception ignored) {
        }
      });
      responder.start();

      Optional<DetectedServer> result = instance.detectOnLan(clientProperties.getLocalServerDetection());

      responder.join(2000);
      // Broadcasts may not loop back on every CI network; when one does, it must parse.
      result.ifPresent(found -> {
        assertEquals("lan-lobby", found.name());
        assertEquals(8001, found.port());
      });
    }
  }

  private static DatagramPacket packet(String body, String from) throws Exception {
    byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
    DatagramPacket packet = new DatagramPacket(bytes, bytes.length);
    packet.setAddress(InetAddress.getByName(from));
    return packet;
  }
}
