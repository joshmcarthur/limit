package com.joshmcarthur.limit.core

import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class LimitDropDetectorTest {
    private fun detector(startingAt: Int): LimitDropDetector =
        LimitDropDetector().also { it.observe(limit = startingAt, speed = 0, tolerance = 3) }

    @Test
    fun aDropWhileOverTheNewLimitAlerts() {
        assertTrue(detector(100).observe(limit = 50, speed = 80, tolerance = 3))
    }

    @Test
    fun aDropWhileAlreadyUnderTheNewLimitDoesNot() {
        assertFalse(detector(100).observe(limit = 50, speed = 48, tolerance = 3))
    }

    @Test
    fun theToleranceDecidesTheEdge() {
        assertFalse(detector(100).observe(limit = 50, speed = 52, tolerance = 3))
        assertTrue(detector(100).observe(limit = 50, speed = 53, tolerance = 3))
    }

    @Test
    fun itAlertsOncePerDrop() {
        val d = detector(100)
        assertTrue(d.observe(limit = 50, speed = 80, tolerance = 3))
        assertFalse(d.observe(limit = 50, speed = 75, tolerance = 3))
        assertFalse(d.observe(limit = 50, speed = 70, tolerance = 3))
    }

    @Test
    fun aRiseOrNoChangeDoesNotAlert() {
        val d = detector(50)
        assertFalse(d.observe(limit = 50, speed = 80, tolerance = 3))
        assertFalse(d.observe(limit = 100, speed = 80, tolerance = 3))
    }

    @Test
    fun eachDropInAStepDownAlerts() {
        val d = detector(100)
        assertTrue(d.observe(limit = 70, speed = 90, tolerance = 3))
        assertTrue(d.observe(limit = 50, speed = 75, tolerance = 3))
        assertTrue(d.observe(limit = 30, speed = 55, tolerance = 3))
    }

    @Test
    fun afterARiseTheNextDropAlertsAgain() {
        val d = detector(100)
        assertTrue(d.observe(limit = 50, speed = 80, tolerance = 3))
        assertFalse(d.observe(limit = 100, speed = 80, tolerance = 3))
        assertTrue(d.observe(limit = 50, speed = 80, tolerance = 3))
    }

    @Test
    fun theFirstLimitSeenIsNotADrop() {
        assertFalse(LimitDropDetector().observe(limit = 30, speed = 80, tolerance = 3))
    }

    @Test
    fun aGapForgetsThePreviousLimit() {
        val d = detector(100)
        assertFalse(d.observe(limit = null, speed = 80, tolerance = 3))
        assertFalse(d.observe(limit = 50, speed = 80, tolerance = 3), "not a drop from anything we knew")
    }

    @Test
    fun noSpeedMeansNoAlert() {
        assertFalse(detector(100).observe(limit = 50, speed = null, tolerance = 3))
    }

    @Test
    fun resetForgetsThePreviousLimit() {
        val d = detector(100)
        d.reset()
        assertFalse(d.observe(limit = 50, speed = 80, tolerance = 3))
    }
}
