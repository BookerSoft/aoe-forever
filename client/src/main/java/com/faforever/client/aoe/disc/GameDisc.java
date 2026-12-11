package com.faforever.client.aoe.disc;

import java.nio.file.Path;

/** A game's setup found on a disc (or a folder copied from one). {@code root} holds the setup and its GAME folder. */
public record GameDisc(DiscGame game, Path root) {
}
