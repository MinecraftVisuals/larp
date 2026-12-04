package com.phantomsky.client;

import net.minecraft.client.MinecraftClient;
import net.minecraft.client.network.ClientPlayerEntity;
import net.minecraft.util.Identifier;

/** Decides when the white hand-outline post effect should be active. */
public final class HandOutline {
	/** assets/phantom_sky/post_effect/hand_outline.json */
	public static final Identifier EFFECT = Identifier.of("phantom_sky", "hand_outline");

	private HandOutline() {
	}

	/**
	 * The effect finds the held item by looking at the depth buffer, which only works while vanilla is
	 * actually drawing the first-person hand. So it is switched on only in exactly those situations,
	 * and only when the main hand holds something (an empty hand would outline the bare arm).
	 */
	public static boolean shouldBeActive(MinecraftClient client) {
		ClientPlayerEntity player = client.player;
		if (player == null || client.world == null) {
			return false;
		}
		if (client.getCameraEntity() != player) {
			return false;
		}
		if (!client.options.getPerspective().isFirstPerson() || client.options.hudHidden) {
			return false;
		}
		if (player.isSpectator() || player.isSleeping()) {
			return false;
		}
		return !player.getMainHandStack().isEmpty();
	}
}
