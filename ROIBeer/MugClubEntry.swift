import Foundation

struct MugClubEntry: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String = ""
    var membershipPrice: Double = 0
    var beerPrice: Double = 7.0
    var numberOfVisits: Int = 12
    var annualBeerConsumption: Int = 12

    var tipPercentage: Double = 20
    var taxPercentage: Double = 8.625
    var includesTip: Bool = true
    var includesTax: Bool = true

    // Per-visit / perk toggles
    var oneDollarOffVisit: Bool = false
    var birthdayBeer: Bool = false
    var includedMerch: Bool = false

    /// Loyalty program: every `loyaltyFreeDrinkInterval` drinks, one is free.
    /// 0 (or less when decoded) means "no loyalty program".
    var loyaltyFreeDrinkInterval: Int = 0

    // Merch perks
    var annualMerchSpend: Double? = nil
    var merchDiscountPercentage: Double = 0

    // Glass size perk
    var extraOunces: Double = 0
    var unit: String = "oz" // "oz" or "ml"

    // Derived display fields
    var isGoodDeal: Bool = false
    var result: String = ""
    var resultExplanation: String = ""
    var details: String = ""
}
