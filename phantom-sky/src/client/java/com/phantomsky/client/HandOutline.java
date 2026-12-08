package com.phantomsky.client;

import net.minecraft.client.MinecraftClient;
import net.minecraft.client.network.ClientPlayerEntity;
import net.minecraft.util.Identifier;

/** Decides which hand-outline post effect (if any) should be active. */
public final class HandOutline {
	/** assets/phantom_sky/post_effect/hand_outline.json: fuchsia outline, used while holding an item. */
	public static final Identifier ITEM_EFFECT = Identifier.of("phantom_sky", "hand_outline");
	/** assets/phantom_sky/post_effect/hand_outline_white.json: white outline, used for the bare hand. */
	public static final Identifier HAND_EFFECT = Identifier.of("phantom_sky", "hand_outline_white");

	private HandOutline() {
	}

	public static boolean isOurs(Identifier id) {
		return ITEM_EFFECT.equals(id) || HAND_EFFECT.equals(id);
	}

	/**
	 * The effect finds the hand/item by looking at the depth buffer, which only works while vanilla is
	 * actually drawing the first-person hand. So it is switched on only in exactly those situations.
	 * Returns the fuchsia effect when either hand holds an item, the white effect for a bare hand,
	 * or null when nothing should be outlined.
	 */
	public static Identifier desiredEffect(MinecraftClient client) {
		ClientPlayerEntity player = client.player;
		if (player == null || client.world == null) {
			return null;
		}
		if (client.getCameraEntity() != player) {
			return null;
		}
		if (!client.options.getPerspective().isFirstPerson() || client.options.hudHidden) {
			return null;
		}
		if (player.isSpectator() || player.isSleeping()) {
			return null;
		}
		boolean holdingItem = !player.getMainHandStack().isEmpty() || !player.getOffHandStack().isEmpty();
		// Only the bare hand gets an outline (white); no outline while holding anything.
		return holdingItem ? null : HAND_EFFECT;
	}
}
