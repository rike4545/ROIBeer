package com.roibeer.app

import java.util.UUID
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min

data class MugClubEntry(
    val id: String = UUID.randomUUID().toString(),
    val name: String = "",
    val membershipPrice: Double = 0.0,
    val beerPrice: Double = 7.0,
    val numberOfVisits: Int = 12,
    val annualBeerConsumption: Int = 12,
    val tipPercentage: Double = 20.0,
    val taxPercentage: Double = 8.625,
    val includesTip: Boolean = true,
    val includesTax: Boolean = true,
    val oneDollarOffVisit: Boolean = false,
    val birthdayBeer: Boolean = false,
    val includedMerch: Boolean = false,
    val loyaltyFreeDrinkInterval: Int = 0,
    val annualMerchSpend: Double? = null,
    val merchDiscountPercentage: Double = 0.0,
    val extraOunces: Double = 0.0,
    val unit: String = "oz",
    val isGoodDeal: Boolean = false,
    val result: String = "",
    val resultExplanation: String = "",
    val details: String = ""
)

/**
 * A copy that can be stored next to the original. Saved rows are keyed by [MugClubEntry.id], so
 * every new save needs its own id or the list shows duplicate keys.
 */
fun MugClubEntry.withNewId(): MugClubEntry = copy(id = UUID.randomUUID().toString())

data class ROISummary(
    val perVisitOutOfPocket: Double,
    val perksValue: Double,
    val spendWithoutMembership: Double,
    val netValue: Double,
    val realizedVisits: Int,
    val neededVisits: Int
)

object ROIEngine {
    fun computeSummary(entry: MugClubEntry): ROISummary {
        val visits = max(entry.numberOfVisits, 0)
        val annualBeers = max(entry.annualBeerConsumption, 0)
        val realizedVisits = min(visits, annualBeers)
        val perVisit = perVisitOutOfPocket(entry)
        val spendWithoutMembership = realizedVisits * perVisit
        val perks = annualPerksValue(entry, realizedVisits)
        val net = perks + spendWithoutMembership - entry.membershipPrice
        val neededRaw = (entry.membershipPrice - perks) / max(perVisit, 0.0001)
        val neededVisits = ceil(max(neededRaw, 0.0)).toInt()

        return ROISummary(
            perVisitOutOfPocket = perVisit,
            perksValue = perks,
            spendWithoutMembership = spendWithoutMembership,
            netValue = net,
            realizedVisits = realizedVisits,
            neededVisits = neededVisits
        )
    }

    fun computedEntry(entry: MugClubEntry, currencyCode: String): MugClubEntry {
        val summary = computeSummary(entry)
        val goodDeal = summary.netValue >= 0.0
        return entry.copy(
            isGoodDeal = goodDeal,
            result = if (goodDeal) "Good deal" else "Not worth it",
            resultExplanation = "Needs ${summary.neededVisits} visits; you plan ${summary.realizedVisits}; net ${summary.netValue.asMoney(currencyCode)}",
            details = listOf(
                "Per visit: ${summary.perVisitOutOfPocket.asMoney(currencyCode)}",
                "Perks value: ${summary.perksValue.asMoney(currencyCode)}",
                "Spend without membership: ${summary.spendWithoutMembership.asMoney(currencyCode)}",
                "Membership price: ${entry.membershipPrice.asMoney(currencyCode)}"
            ).joinToString("\n")
        )
    }

    private fun perVisitOutOfPocket(entry: MugClubEntry): Double {
        var perVisit = entry.beerPrice
        if (entry.includesTip) {
            perVisit += perVisit * (entry.tipPercentage / 100.0)
        }
        if (entry.includesTax) {
            perVisit += perVisit * (entry.taxPercentage / 100.0)
        }
        if (entry.oneDollarOffVisit) {
            perVisit -= 1.0
        }
        return max(perVisit, 0.0)
    }

    private fun annualPerksValue(entry: MugClubEntry, realizedVisits: Int): Double {
        var total = 0.0
        if (entry.birthdayBeer) {
            total += perVisitOutOfPocket(entry)
        }
        val merchSpend = entry.annualMerchSpend ?: 0.0
        if (merchSpend > 0.0 && entry.includedMerch) {
            total += merchSpend
        } else if (merchSpend > 0.0 && entry.merchDiscountPercentage > 0.0) {
            total += merchSpend * (entry.merchDiscountPercentage / 100.0)
        }
        val baseOzPrice = if (entry.beerPrice > 0.0) entry.beerPrice / 16.0 else 0.0
        val extraOz = if (entry.unit.lowercase() == "ml") entry.extraOunces * 0.033814 else entry.extraOunces
        if (extraOz > 0.0 && baseOzPrice > 0.0 && realizedVisits > 0) {
            total += baseOzPrice * extraOz * realizedVisits
        }
        val interval = max(entry.loyaltyFreeDrinkInterval, 0)
        if (interval > 0 && realizedVisits > 0) {
            total += (realizedVisits / interval) * perVisitOutOfPocket(entry)
        }
        return total
    }
}
