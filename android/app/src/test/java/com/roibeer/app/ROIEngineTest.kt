package com.roibeer.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ROIEngineTest {
    @Test
    fun sampleEntryMatchesIosMath() {
        val entry = MugClubEntry(
            membershipPrice = 120.0,
            beerPrice = 7.0,
            numberOfVisits = 12,
            annualBeerConsumption = 12,
            tipPercentage = 20.0,
            taxPercentage = 8.625,
            includesTip = true,
            includesTax = true,
            oneDollarOffVisit = true,
            birthdayBeer = true,
            loyaltyFreeDrinkInterval = 10,
            annualMerchSpend = 60.0,
            merchDiscountPercentage = 15.0,
            extraOunces = 2.0,
            unit = "oz"
        )

        val summary = ROIEngine.computeSummary(entry)

        assertEquals(8.12, summary.perVisitOutOfPocket, 0.01)
        assertEquals(35.75, summary.perksValue, 0.01)
        assertEquals(97.49, summary.spendWithoutMembership, 0.01)
        assertEquals(13.24, summary.netValue, 0.01)
        assertEquals(12, summary.realizedVisits)
        assertEquals(11, summary.neededVisits)
        assertTrue(ROIEngine.computedEntry(entry, "USD").isGoodDeal)
    }

    @Test
    fun limitedAnnualConsumptionCapsRealizedVisits() {
        val entry = MugClubEntry(
            membershipPrice = 100.0,
            beerPrice = 10.0,
            numberOfVisits = 20,
            annualBeerConsumption = 8,
            includesTip = false,
            includesTax = false
        )

        val summary = ROIEngine.computeSummary(entry)

        assertEquals(8, summary.realizedVisits)
        assertEquals(-20.0, summary.netValue, 0.01)
        assertEquals(10, summary.neededVisits)
    }

    @Test
    fun mlExtraSizeIsConvertedToOunces() {
        val entry = MugClubEntry(
            membershipPrice = 0.0,
            beerPrice = 8.0,
            numberOfVisits = 10,
            annualBeerConsumption = 10,
            includesTip = false,
            includesTax = false,
            extraOunces = 100.0,
            unit = "ml"
        )

        val summary = ROIEngine.computeSummary(entry)

        assertEquals(16.91, summary.perksValue, 0.01)
        assertEquals(96.91, summary.netValue, 0.01)
    }

    @Test
    fun includedMerchUsesAnnualMerchSpendAsPerkValue() {
        val entry = MugClubEntry(
            membershipPrice = 100.0,
            beerPrice = 10.0,
            numberOfVisits = 5,
            annualBeerConsumption = 5,
            includesTip = false,
            includesTax = false,
            includedMerch = true,
            annualMerchSpend = 40.0,
            merchDiscountPercentage = 10.0
        )

        val summary = ROIEngine.computeSummary(entry)

        assertEquals(40.0, summary.perksValue, 0.01)
        assertEquals(-10.0, summary.netValue, 0.01)
    }

    @Test
    fun loyaltyProgramGivesOneFreeDrinkPerInterval() {
        val entry = MugClubEntry(
            membershipPrice = 0.0,
            beerPrice = 10.0,
            numberOfVisits = 25,
            annualBeerConsumption = 25,
            includesTip = false,
            includesTax = false,
            loyaltyFreeDrinkInterval = 10
        )

        val summary = ROIEngine.computeSummary(entry)

        // 25 drinks at a 10-drink interval is two free drinks, worth $10 each.
        assertEquals(20.0, summary.perksValue, 0.01)
    }

    @Test
    fun birthdayBeerAndOneDollarOffAreValuedAtTheDiscountedVisitPrice() {
        val entry = MugClubEntry(
            membershipPrice = 0.0,
            beerPrice = 7.0,
            numberOfVisits = 1,
            annualBeerConsumption = 1,
            includesTip = false,
            includesTax = false,
            oneDollarOffVisit = true,
            birthdayBeer = true
        )

        val summary = ROIEngine.computeSummary(entry)

        assertEquals(6.0, summary.perVisitOutOfPocket, 0.01)
        assertEquals(6.0, summary.perksValue, 0.01)
    }

    @Test
    fun zeroBeerPriceDoesNotDivideByZero() {
        val entry = MugClubEntry(
            membershipPrice = 50.0,
            beerPrice = 0.0,
            numberOfVisits = 5,
            annualBeerConsumption = 5,
            includesTip = false,
            includesTax = false
        )

        val summary = ROIEngine.computeSummary(entry)

        assertEquals(0.0, summary.perVisitOutOfPocket, 0.0001)
        assertEquals(-50.0, summary.netValue, 0.01)
    }

    @Test
    fun withNewIdKeepsContentButChangesKey() {
        val original = MugClubEntry(name = "Downtown", membershipPrice = 120.0)

        val copy = original.withNewId()

        assertNotEquals(original.id, copy.id)
        assertEquals(original.name, copy.name)
        assertEquals(original.membershipPrice, copy.membershipPrice, 0.0)
    }
}
