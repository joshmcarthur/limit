package com.joshmcarthur.limit

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.VibrationEffect
import android.os.Vibrator

/**
 * The alert for a drop in the limit: a short chime, a vibration, or both. The chime is played as
 * navigation guidance, so it lowers other audio for its length and then gives it back. It plays from the
 * drive's foreground service, so it works with the screen off.
 */
class LimitAlerts(private val context: Context) {
    private val audio = context.getSystemService(AudioManager::class.java)
    private val vibrator = context.getSystemService(Vibrator::class.java)
    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ASSISTANCE_NAVIGATION_GUIDANCE)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
        .build()
    private val focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
        .setAudioAttributes(attributes)
        .build()

    fun play(chime: Boolean, haptic: Boolean) {
        if (chime) playChime()
        if (haptic) buzz()
    }

    private fun playChime() {
        audio.requestAudioFocus(focus)
        val player = MediaPlayer.create(context, R.raw.limit_chime, attributes, audio.generateAudioSessionId())
        if (player == null) {
            audio.abandonAudioFocusRequest(focus)
            return
        }
        player.setOnCompletionListener {
            it.release()
            audio.abandonAudioFocusRequest(focus)
        }
        player.start()
    }

    private fun buzz() {
        vibrator?.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 120, 80, 120), -1))
    }
}
