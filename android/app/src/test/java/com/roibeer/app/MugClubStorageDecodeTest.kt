package com.roibeer.app

import com.google.gson.Gson
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class MugClubStorageDecodeTest {
    @Test
    fun missingOrBrokenStorageDecodesToEmpty() {
        assertTrue(decodeMugClubEntries(null).isEmpty())
        assertTrue(decodeMugClubEntries("").isEmpty())
        assertTrue(decodeMugClubEntries("not json").isEmpty())
        assertTrue(decodeMugClubEntries("[]").isEmpty())
        assertNull(decodeMugClubEntry(null))
        assertNull(decodeMugClubEntry("{broken"))
    }

    @Test
    fun savedListRoundTripsUnchanged() {
        val entries = listOf(
            MugClubEntry(name = "Downtown", membershipPrice = 120.0, annualMerchSpend = 60.0, unit = "ml"),
            MugClubEntry(name = "Uptown", membershipPrice = 0.0, loyaltyFreeDrinkInterval = 10)
        )

        val decoded = decodeMugClubEntries(Gson().toJson(entries))

        assertEquals(entries, decoded)
    }

    @Test
    fun olderSavesWithFewerFieldsGetKotlinDefaults() {
        val decoded = decodeMugClubEntries("""[{"name":"Old club","membershipPrice":100.0}]""")

        assertEquals(1, decoded.size)
        assertEquals("Old club", decoded[0].name)
        assertEquals(100.0, decoded[0].membershipPrice, 0.0)
        assertEquals(7.0, decoded[0].beerPrice, 0.0)
        assertEquals("oz", decoded[0].unit)
        assertFalse(decoded[0].id.isBlank())
    }

    @Test
    fun explicitNullFieldsAreRepairedInsteadOfCrashing() {
        val decoded = decodeMugClubEntries("""[{"id":null,"name":null,"unit":null}]""")

        assertEquals(1, decoded.size)
        assertEquals("", decoded[0].name)
        assertEquals("oz", decoded[0].unit)
        assertFalse(decoded[0].id.isBlank())
    }

    @Test
    fun nullElementsAreDroppedAndEachEntryGetsAnId() {
        val decoded = decodeMugClubEntries("""[null,{"name":"A"},{"name":"B"}]""")

        assertEquals(listOf("A", "B"), decoded.map { it.name })
        assertFalse(decoded[0].id == decoded[1].id)
    }
}
