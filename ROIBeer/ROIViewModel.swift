import SwiftUI
import Foundation

@MainActor
final class ROIViewModel: ObservableObject {
    struct ROISummary: Hashable {
        let perVisitOutOfPocket: Double
        let perksValue: Double
        let spendWithoutMembership: Double
        let netValue: Double
        let realizedVisits: Int
        let neededVisits: Int
    }

    @Published var currentEntry: MugClubEntry = .defaultFromSettings()
    @Published private(set) var savedEntries: [MugClubEntry] = []
    
    init() {
        savedEntries = MugClubStorage.load()
    }
    
    // MARK: - Persistence
    
    func saveCurrentAsNew() {
        var entry = currentEntry
        computeROI(&entry)
        savedEntries.append(entry)
        MugClubStorage.save(savedEntries)
    }
    
    func replace(_ entry: MugClubEntry) {
        if let idx = savedEntries.firstIndex(where: { $0.id == entry.id }) {
            var updated = entry
            computeROI(&updated)
            savedEntries[idx] = updated
            MugClubStorage.save(savedEntries)
        }
    }
    
    func deleteEntry(_ entry: MugClubEntry) {
        savedEntries.removeAll { $0.id == entry.id }
        MugClubStorage.save(savedEntries)
    }

    func duplicateEntry(_ entry: MugClubEntry) {
        var copy = entry
        copy.id = UUID()
        computeROI(&copy)
        savedEntries.insert(copy, at: 0)
        MugClubStorage.save(savedEntries)
    }
    
    func clearAllEntries() {
        savedEntries.removeAll()
        MugClubStorage.save(savedEntries)
    }

    func applyDefaultsToCurrentEntry() {
        var entry = currentEntry
        SettingsStore.applyDefaults(to: &entry)
        computeROI(&entry)
        currentEntry = entry
    }

    func refreshComputedEntries() {
        savedEntries = savedEntries.map { item in
            var e = item
            computeROI(&e)
            return e
        }
        var current = currentEntry
        computeROI(&current)
        currentEntry = current
        MugClubStorage.save(savedEntries)
    }

    func addSampleEntry() {
        var sample = MugClubEntry(
            name: "Downtown Mug Club",
            membershipPrice: 120,
            beerPrice: 7,
            numberOfVisits: 12,
            annualBeerConsumption: 12,
            tipPercentage: 20,
            taxPercentage: 8.625,
            includesTip: true,
            includesTax: true,
            oneDollarOffVisit: true,
            birthdayBeer: true,
            includedMerch: false,
            loyaltyFreeDrinkInterval: 10,
            annualMerchSpend: 60,
            merchDiscountPercentage: 15,
            extraOunces: 2,
            unit: "oz",
            isGoodDeal: false,
            result: "",
            resultExplanation: "",
            details: ""
        )
        computeROI(&sample)
        savedEntries.insert(sample, at: 0)
        MugClubStorage.save(savedEntries)
    }
    
    // MARK: - Public ROI helper
    
    func recompute(_ entry: inout MugClubEntry) {
        computeROI(&entry)
    }

    func computeSummary(for entry: MugClubEntry) -> ROISummary {
        calculate(entry)
    }

    func computedEntry(_ entry: MugClubEntry) -> MugClubEntry {
        var e = entry
        computeROI(&e)
        return e
    }
    
    // MARK: - Core pricing helpers
    
    /// Per-visit cash out of pocket based on the *user's* configured price,
    /// plus optional tip/tax, minus $1 if the deal is configured that way.
    private func perVisitOutOfPocket(_ e: MugClubEntry) -> Double {
        var per = e.beerPrice
        
        if e.includesTip {
            per += per * (e.tipPercentage / 100.0)
        }
        if e.includesTax {
            per += per * (e.taxPercentage / 100.0)
        }
        if e.oneDollarOffVisit {
            per -= 1.0
        }
        
        return max(per, 0)
    }
    
    /// Annual perk value at the *same* realized visit count used in ROI.
    /// - Parameters:
    ///   - e: Current entry configuration.
    ///   - realizedVisits: min(numberOfVisits, annualBeerConsumption).
    private func annualPerksValue(_ e: MugClubEntry, realizedVisits: Int) -> Double {
        var total: Double = 0
        
        // Birthday beer: value it at one full visit's out-of-pocket.
        if e.birthdayBeer {
            total += perVisitOutOfPocket(e)
        }
        
        // Merch discount
        if let spend = e.annualMerchSpend,
           spend > 0,
           e.merchDiscountPercentage > 0 {
            total += spend * (e.merchDiscountPercentage / 100.0)
        }
        
        // Extra ounces per visit (convert ml → oz if needed)
        let baseOzPrice: Double
        if e.beerPrice > 0 {
            baseOzPrice = e.beerPrice / 16.0
        } else {
            baseOzPrice = 0
        }
        
        let extraOz: Double
        if e.unit.lowercased() == "ml" {
            extraOz = e.extraOunces * 0.033814
        } else {
            extraOz = e.extraOunces
        }
        
        if extraOz > 0,
           baseOzPrice > 0,
           realizedVisits > 0 {
            total += baseOzPrice * extraOz * Double(realizedVisits)
        }
        
        // Loyalty program: every X drinks, one free.
        let interval = max(e.loyaltyFreeDrinkInterval, 0)
        if interval > 0, realizedVisits > 0 {
            let freeDrinks = realizedVisits / interval // floor
            if freeDrinks > 0 {
                total += Double(freeDrinks) * perVisitOutOfPocket(e)
            }
        }
        
        return total
    }
    
    // MARK: - ROI engine
    
    private func calculate(_ e: MugClubEntry) -> ROISummary {
        let visits = max(e.numberOfVisits, 0)
        let annualBeers = max(e.annualBeerConsumption, 0)
        let realizedVisits = min(visits, annualBeers)

        let perVisit = perVisitOutOfPocket(e)
        let spendWithoutMembership = Double(realizedVisits) * perVisit
        let perks = annualPerksValue(e, realizedVisits: realizedVisits)

        let net = perks + spendWithoutMembership - e.membershipPrice

        let effectivePerVisit = max(perVisit, 0.0001)
        let neededRaw = (e.membershipPrice - perks) / effectivePerVisit
        let needed = max(0.0, neededRaw)
        let neededInt = Int(ceil(needed))

        return ROISummary(
            perVisitOutOfPocket: perVisit,
            perksValue: perks,
            spendWithoutMembership: spendWithoutMembership,
            netValue: net,
            realizedVisits: realizedVisits,
            neededVisits: neededInt
        )
    }

    private func computeROI(_ e: inout MugClubEntry) {
        let summary = calculate(e)

        e.isGoodDeal = summary.netValue >= 0
        
        // Localized "good deal" vs "not worth it"
        e.result = e.isGoodDeal
            ? NSLocalizedString("result_good_deal", comment: "Good deal")
            : NSLocalizedString("result_not_worth", comment: "Not worth it")

        // Currency formatting
        let code = SettingsStore.currencyCode
        let netString = summary.netValue.formatted(.currency(code: code))
        
        e.resultExplanation = String(
            format: NSLocalizedString("result_explainer_fmt",
                                      comment: "Needs %d visits; you plan %d; net %@"),
            summary.neededVisits,
            summary.realizedVisits,
            netString
        )
        
        e.details = """
        \(NSLocalizedString("label_per_visit", comment: "")): \(summary.perVisitOutOfPocket.formatted(.currency(code: code)))
        \(NSLocalizedString("label_perks_value", comment: "")): \(summary.perksValue.formatted(.currency(code: code)))
        \(NSLocalizedString("label_spend_without", comment: "")): \(summary.spendWithoutMembership.formatted(.currency(code: code)))
        \(NSLocalizedString("label_membership_price", comment: "")): \(e.membershipPrice.formatted(.currency(code: code)))
        """
    }
}
