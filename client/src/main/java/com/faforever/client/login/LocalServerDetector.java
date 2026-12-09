package com.faforever.client.login;

import com.faforever.client.config.ClientProperties;
import com.google.gson.FieldNamingPolicy;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonSyntaxException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.InterfaceAddress;
import java.net.NetworkInterface;
import java.net.Socket;
import java.net.SocketTimeoutException;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.Optional;
import java.util.Set;
import java.util.concurrent.CompletableFuture;

/**
 * Finds an AoE Forever lobby server near this computer, before the client falls back to the
 * configured (prod) server:
 * <ol>
 *   <li>a lobby listening on this computer (localhost, lobby port), then</li>
 *   <li>a lobby on the LAN that answers a UDP broadcast (see the server's lan_discovery.py).</li>
 * </ol>
 */
@Slf4j
@Component
public class LocalServerDetector {

  static final String DISCOVERY_REQUEST = "AOEF_DISCOVER";
  static final String SERVICE_NAME = "aoe-forever-lobby";

  private final ClientProperties clientProperties;
  private final Gson gson = new GsonBuilder()
      .setFieldNamingPolicy(FieldNamingPolicy.LOWER_CASE_WITH_UNDERSCORES)
      .create();

  public LocalServerDetector(ClientProperties clientProperties) {
    this.clientProperties = clientProperties;
  }

  /** A lobby server that was found, and where. */
  public record DetectedServer(String host, int port, String name, boolean onThisComputer) {
  }

  /** The JSON a server sends back to a discovery broadcast. */
  static class DiscoveryReply {
    String service;
    int version;
    String name;
    int lobbyPort;
    int jsonPort;
  }

  public CompletableFuture<Optional<DetectedServer>> detect() {
    ClientProperties.LocalServerDetection settings = clientProperties.getLocalServerDetection();
    if (!settings.isEnabled()) {
      return CompletableFuture.completedFuture(Optional.empty());
    }
    return CompletableFuture.supplyAsync(() -> {
      Optional<DetectedServer> local = detectOnThisComputer(settings);
      if (local.isPresent()) {
        return local;
      }
      return detectOnLan(settings);
    }).exceptionally(throwable -> {
      log.warn("Local server detection failed", throwable);
      return Optional.empty();
    });
  }

  Optional<DetectedServer> detectOnThisComputer(ClientProperties.LocalServerDetection settings) {
    int port = settings.getLobbyPort();
    try (Socket socket = new Socket()) {
      socket.connect(new InetSocketAddress(InetAddress.getLoopbackAddress(), port), settings.getLocalhostTimeoutMillis());
      log.info("Found a lobby server on this computer, port {}", port);
      return Optional.of(new DetectedServer("127.0.0.1", port, "This computer", true));
    } catch (IOException e) {
      log.debug("No lobby server on this computer, port {}", port);
      return Optional.empty();
    }
  }

  Optional<DetectedServer> detectOnLan(ClientProperties.LocalServerDetection settings) {
    byte[] request = DISCOVERY_REQUEST.getBytes(StandardCharsets.US_ASCII);
    try (DatagramSocket socket = new DatagramSocket()) {
      socket.setBroadcast(true);
      for (InetAddress target : broadcastAddresses()) {
        try {
          socket.send(new DatagramPacket(request, request.length, target, settings.getDiscoveryPort()));
        } catch (IOException e) {
          log.debug("Could not send discovery broadcast to {}", target, e);
        }
      }

      long deadline = System.currentTimeMillis() + settings.getDiscoveryTimeoutMillis();
      byte[] buffer = new byte[2048];
      while (true) {
        int remaining = (int) (deadline - System.currentTimeMillis());
        if (remaining <= 0) {
          break;
        }
        socket.setSoTimeout(remaining);
        DatagramPacket packet = new DatagramPacket(buffer, buffer.length);
        try {
          socket.receive(packet);
        } catch (SocketTimeoutException e) {
          break;
        }
        Optional<DetectedServer> server = parseReply(packet);
        if (server.isPresent()) {
          log.info("Found lobby server {} on the LAN at {}:{}", server.get().name(), server.get().host(), server.get().port());
          return server;
        }
      }
    } catch (IOException e) {
      log.warn("LAN discovery failed", e);
    }
    log.debug("No lobby server answered on the LAN");
    return Optional.empty();
  }

  Optional<DetectedServer> parseReply(DatagramPacket packet) {
    String json = new String(packet.getData(), packet.getOffset(), packet.getLength(), StandardCharsets.UTF_8);
    DiscoveryReply reply;
    try {
      reply = gson.fromJson(json, DiscoveryReply.class);
    } catch (JsonSyntaxException e) {
      return Optional.empty();
    }
    if (reply == null || !SERVICE_NAME.equals(reply.service) || reply.lobbyPort <= 0 || reply.lobbyPort > 65535) {
      return Optional.empty();
    }
    String host = packet.getAddress().getHostAddress();
    String name = reply.name == null || reply.name.isBlank() ? host : reply.name;
    return Optional.of(new DetectedServer(host, reply.lobbyPort, name, false));
  }

  private static Set<InetAddress> broadcastAddresses() throws IOException {
    Set<InetAddress> addresses = new LinkedHashSet<>();
    for (NetworkInterface networkInterface : Collections.list(NetworkInterface.getNetworkInterfaces())) {
      if (!networkInterface.isUp() || networkInterface.isLoopback()) {
        continue;
      }
      for (InterfaceAddress address : networkInterface.getInterfaceAddresses()) {
        if (address.getBroadcast() != null) {
          addresses.add(address.getBroadcast());
        }
      }
    }
    addresses.add(InetAddress.getByName("255.255.255.255"));
    return addresses;
  }
}
