package com.roibeer.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test
import java.util.Locale

class InputParsingTest {
    @Before
    fun useUsLocale() {
        Locale.setDefault(Locale.US)
    }

    @Test
    fun acceptsDotOrCommaAsDecimalSeparator() {
        assertEquals(12.5, parseDecimalInput("12.5")!!, 0.0)
        assertEquals(12.5, parseDecimalInput("12,5")!!, 0.0)
        assertEquals(0.5, parseDecimalInput(".5")!!, 0.0)
        assertEquals(1.0, parseDecimalInput("1.")!!, 0.0)
    }

    @Test
    fun commaFollowedByThreeDigitsIsAThousandsSeparator() {
        assertEquals(1200.0, parseDecimalInput("1,200")!!, 0.0)
        assertEquals(1_000_000.0, parseDecimalInput("1,000,000")!!, 0.0)
        assertEquals(1200.5, parseDecimalInput("1,200.50")!!, 0.0)
    }

    @Test
    fun rejectsNonNumbers() {
        assertNull(parseDecimalInput(""))
        assertNull(parseDecimalInput("   "))
        assertNull(parseDecimalInput("."))
        assertNull(parseDecimalInput("1.2.3"))
    }

    @Test
    fun formatDoesNotLeaveAFieldBlankForZeroOnceParsed() {
        assertEquals("", formatDecimalInput(0.0))
        assertEquals("120", formatDecimalInput(120.0))
        assertEquals("12.5", formatDecimalInput(12.5))
        assertEquals("8.63", formatDecimalInput(8.625))
    }

    @Test
    fun formatThenParseRoundTrips() {
        for (value in listOf(7.0, 12.5, 120.0, 0.75)) {
            assertEquals(value, parseDecimalInput(formatDecimalInput(value))!!, 0.0)
        }
    }

    @Test
    fun percentLabelShowsZeroAndRoundsToTwoPlaces() {
        assertEquals("0%", 0.0.percentLabel())
        assertEquals("20%", 20.0.percentLabel())
        assertEquals("8.63%", 8.625.percentLabel())
    }
}
