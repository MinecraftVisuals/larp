package com.phantomsky.client.mixin;

import com.phantomsky.client.HandOutline;
import net.minecraft.client.MinecraftClient;
import net.minecraft.client.render.GameRenderer;
import net.minecraft.client.render.RenderTickCounter;
import net.minecraft.util.Identifier;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfo;

/**
 * Switches the hand-outline post effect on and off at the start of every frame.
 * It never replaces another post effect (for example the creeper view while spectating).
 */
@Mixin(GameRenderer.class)
public abstract class GameRendererMixin {
	@Inject(method = "render", at = @At("HEAD"))
	private void phantomsky$updateHandOutline(RenderTickCounter tickCounter, boolean tick, CallbackInfo ci) {
		GameRenderer self = (GameRenderer) (Object) this;
		Identifier current = self.getPostProcessorId();

		if (HandOutline.shouldBeActive(MinecraftClient.getInstance())) {
			if (current == null) {
				self.setPostProcessor(HandOutline.EFFECT);
			}
		} else if (HandOutline.EFFECT.equals(current)) {
			self.clearPostProcessor();
		}
	}
}
