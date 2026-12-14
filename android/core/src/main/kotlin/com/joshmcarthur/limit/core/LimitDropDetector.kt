package com.joshmcarthur.limit.core

/**
 * Decides when to tell the driver the limit has dropped. It says yes once per drop, and only when the driver
 * is over the new limit by the "over" tolerance, so it never sounds for a driver who is already slow enough.
 *
 * Fed the confirmed limit (already debounced by [ZoneConfirmer]), so one stray fix near a boundary can't
 * set it off.
 */
class LimitDropDetector {
    private var previous: Int? = null

    /**
     * [limit] is the confirmed limit in km/h, or null when the sign has no number to compare (no fix, no
     * data, a variable sign). [speed] is whole km/h as displayed.
     */
    fun observe(limit: Int?, speed: Int?, tolerance: Int): Boolean {
        if (limit == null) {
            // After a gap the first limit seen is not a drop from anything.
            previous = null
            return false
        }
        val before = previous
        previous = limit
        if (before == null || limit >= before || speed == null) return false
        return speed - limit >= tolerance
    }

    fun reset() {
        previous = null
    }
}
