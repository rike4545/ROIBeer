import Foundation

/// A single beer style with its BJCP 2021 vital statistics (ranges).
struct BeerStyle: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let category: String
    let ogLow: Double, ogHigh: Double
    let fgLow: Double, fgHigh: Double
    let abvLow: Double, abvHigh: Double
    let ibuLow: Int, ibuHigh: Int
    let srmLow: Double, srmHigh: Double
}

/// Curated subset of common BJCP 2021 styles with vital statistics.
/// Numbers follow the published 2021 guidelines; this is a browsing aid, not a
/// substitute for the full guidelines.
enum BeerStyleData {
    static let styles: [BeerStyle] = [
        // Pale lagers
        BeerStyle(name: "American Light Lager", category: "Pale Lager", ogLow: 1.028, ogHigh: 1.040, fgLow: 0.998, fgHigh: 1.008, abvLow: 2.8, abvHigh: 4.2, ibuLow: 8, ibuHigh: 12, srmLow: 2, srmHigh: 3),
        BeerStyle(name: "American Lager", category: "Pale Lager", ogLow: 1.040, ogHigh: 1.050, fgLow: 1.004, fgHigh: 1.010, abvLow: 4.2, abvHigh: 5.3, ibuLow: 8, ibuHigh: 18, srmLow: 2, srmHigh: 4),
        BeerStyle(name: "Munich Helles", category: "Pale Lager", ogLow: 1.044, ogHigh: 1.048, fgLow: 1.006, fgHigh: 1.012, abvLow: 4.7, abvHigh: 5.4, ibuLow: 16, ibuHigh: 22, srmLow: 3, srmHigh: 5),
        BeerStyle(name: "German Pils", category: "Pale Lager", ogLow: 1.044, ogHigh: 1.050, fgLow: 1.008, fgHigh: 1.013, abvLow: 4.4, abvHigh: 5.2, ibuLow: 22, ibuHigh: 40, srmLow: 2, srmHigh: 5),
        BeerStyle(name: "Czech Premium Pale Lager", category: "Pale Lager", ogLow: 1.044, ogHigh: 1.060, fgLow: 1.013, fgHigh: 1.017, abvLow: 4.2, abvHigh: 5.8, ibuLow: 30, ibuHigh: 45, srmLow: 3.5, srmHigh: 6),
        // Amber / dark lagers
        BeerStyle(name: "Vienna Lager", category: "Amber Lager", ogLow: 1.048, ogHigh: 1.055, fgLow: 1.010, fgHigh: 1.014, abvLow: 4.7, abvHigh: 5.5, ibuLow: 18, ibuHigh: 30, srmLow: 9, srmHigh: 15),
        BeerStyle(name: "Märzen", category: "Amber Lager", ogLow: 1.054, ogHigh: 1.060, fgLow: 1.010, fgHigh: 1.014, abvLow: 5.6, abvHigh: 6.3, ibuLow: 18, ibuHigh: 24, srmLow: 8, srmHigh: 17),
        BeerStyle(name: "Munich Dunkel", category: "Dark Lager", ogLow: 1.048, ogHigh: 1.056, fgLow: 1.010, fgHigh: 1.016, abvLow: 4.5, abvHigh: 5.6, ibuLow: 18, ibuHigh: 28, srmLow: 14, srmHigh: 28),
        BeerStyle(name: "Schwarzbier", category: "Dark Lager", ogLow: 1.046, ogHigh: 1.052, fgLow: 1.010, fgHigh: 1.016, abvLow: 4.4, abvHigh: 5.4, ibuLow: 20, ibuHigh: 30, srmLow: 17, srmHigh: 30),
        BeerStyle(name: "Doppelbock", category: "Bock", ogLow: 1.072, ogHigh: 1.112, fgLow: 1.016, fgHigh: 1.024, abvLow: 7.0, abvHigh: 10.0, ibuLow: 16, ibuHigh: 26, srmLow: 6, srmHigh: 25),
        // Wheat
        BeerStyle(name: "Weissbier (Hefeweizen)", category: "Wheat", ogLow: 1.044, ogHigh: 1.052, fgLow: 1.010, fgHigh: 1.014, abvLow: 4.3, abvHigh: 5.6, ibuLow: 8, ibuHigh: 15, srmLow: 2, srmHigh: 6),
        BeerStyle(name: "Witbier", category: "Wheat", ogLow: 1.044, ogHigh: 1.052, fgLow: 1.008, fgHigh: 1.012, abvLow: 4.5, abvHigh: 5.5, ibuLow: 8, ibuHigh: 20, srmLow: 2, srmHigh: 4),
        // Pale ales / hoppy
        BeerStyle(name: "Blonde Ale", category: "Pale Ale", ogLow: 1.038, ogHigh: 1.054, fgLow: 1.008, fgHigh: 1.013, abvLow: 3.8, abvHigh: 5.5, ibuLow: 15, ibuHigh: 28, srmLow: 3, srmHigh: 6),
        BeerStyle(name: "Kölsch", category: "Pale Ale", ogLow: 1.044, ogHigh: 1.050, fgLow: 1.007, fgHigh: 1.011, abvLow: 4.4, abvHigh: 5.2, ibuLow: 18, ibuHigh: 30, srmLow: 3.5, srmHigh: 5),
        BeerStyle(name: "American Pale Ale", category: "Pale Ale", ogLow: 1.045, ogHigh: 1.060, fgLow: 1.010, fgHigh: 1.015, abvLow: 4.5, abvHigh: 6.2, ibuLow: 30, ibuHigh: 50, srmLow: 5, srmHigh: 10),
        BeerStyle(name: "American Amber Ale", category: "Amber Ale", ogLow: 1.045, ogHigh: 1.060, fgLow: 1.010, fgHigh: 1.015, abvLow: 4.5, abvHigh: 6.2, ibuLow: 25, ibuHigh: 40, srmLow: 10, srmHigh: 17),
        BeerStyle(name: "American IPA", category: "IPA", ogLow: 1.056, ogHigh: 1.070, fgLow: 1.008, fgHigh: 1.014, abvLow: 5.5, abvHigh: 7.5, ibuLow: 40, ibuHigh: 70, srmLow: 6, srmHigh: 14),
        BeerStyle(name: "Hazy IPA", category: "IPA", ogLow: 1.060, ogHigh: 1.085, fgLow: 1.010, fgHigh: 1.015, abvLow: 6.0, abvHigh: 9.0, ibuLow: 25, ibuHigh: 60, srmLow: 3, srmHigh: 7),
        BeerStyle(name: "Double IPA", category: "IPA", ogLow: 1.065, ogHigh: 1.085, fgLow: 1.008, fgHigh: 1.018, abvLow: 7.5, abvHigh: 10.0, ibuLow: 60, ibuHigh: 120, srmLow: 6, srmHigh: 14),
        BeerStyle(name: "English IPA", category: "IPA", ogLow: 1.050, ogHigh: 1.075, fgLow: 1.010, fgHigh: 1.018, abvLow: 5.0, abvHigh: 7.5, ibuLow: 40, ibuHigh: 60, srmLow: 6, srmHigh: 14),
        // British ales
        BeerStyle(name: "Ordinary Bitter", category: "British Ale", ogLow: 1.030, ogHigh: 1.039, fgLow: 1.007, fgHigh: 1.011, abvLow: 3.2, abvHigh: 3.8, ibuLow: 25, ibuHigh: 35, srmLow: 8, srmHigh: 14),
        BeerStyle(name: "Best Bitter", category: "British Ale", ogLow: 1.040, ogHigh: 1.048, fgLow: 1.008, fgHigh: 1.012, abvLow: 3.8, abvHigh: 4.6, ibuLow: 25, ibuHigh: 40, srmLow: 8, srmHigh: 16),
        BeerStyle(name: "Strong Bitter (ESB)", category: "British Ale", ogLow: 1.048, ogHigh: 1.060, fgLow: 1.010, fgHigh: 1.016, abvLow: 4.6, abvHigh: 6.2, ibuLow: 30, ibuHigh: 50, srmLow: 8, srmHigh: 18),
        BeerStyle(name: "British Brown Ale", category: "British Ale", ogLow: 1.040, ogHigh: 1.052, fgLow: 1.008, fgHigh: 1.013, abvLow: 4.2, abvHigh: 5.4, ibuLow: 20, ibuHigh: 30, srmLow: 12, srmHigh: 22),
        // Porters & stouts
        BeerStyle(name: "English Porter", category: "Porter", ogLow: 1.040, ogHigh: 1.052, fgLow: 1.008, fgHigh: 1.014, abvLow: 4.0, abvHigh: 5.4, ibuLow: 18, ibuHigh: 35, srmLow: 20, srmHigh: 30),
        BeerStyle(name: "American Porter", category: "Porter", ogLow: 1.050, ogHigh: 1.070, fgLow: 1.012, fgHigh: 1.018, abvLow: 4.8, abvHigh: 6.5, ibuLow: 25, ibuHigh: 50, srmLow: 22, srmHigh: 40),
        BeerStyle(name: "Irish Stout", category: "Stout", ogLow: 1.036, ogHigh: 1.044, fgLow: 1.007, fgHigh: 1.011, abvLow: 4.0, abvHigh: 4.5, ibuLow: 25, ibuHigh: 45, srmLow: 25, srmHigh: 40),
        BeerStyle(name: "Sweet Stout", category: "Stout", ogLow: 1.044, ogHigh: 1.060, fgLow: 1.012, fgHigh: 1.024, abvLow: 4.0, abvHigh: 6.0, ibuLow: 20, ibuHigh: 40, srmLow: 30, srmHigh: 40),
        BeerStyle(name: "Oatmeal Stout", category: "Stout", ogLow: 1.045, ogHigh: 1.065, fgLow: 1.010, fgHigh: 1.018, abvLow: 4.2, abvHigh: 5.9, ibuLow: 25, ibuHigh: 40, srmLow: 22, srmHigh: 40),
        BeerStyle(name: "American Stout", category: "Stout", ogLow: 1.050, ogHigh: 1.075, fgLow: 1.010, fgHigh: 1.022, abvLow: 5.0, abvHigh: 7.0, ibuLow: 35, ibuHigh: 75, srmLow: 30, srmHigh: 40),
        BeerStyle(name: "Imperial Stout", category: "Stout", ogLow: 1.075, ogHigh: 1.115, fgLow: 1.018, fgHigh: 1.030, abvLow: 8.0, abvHigh: 12.0, ibuLow: 50, ibuHigh: 90, srmLow: 30, srmHigh: 40),
        // Belgian
        BeerStyle(name: "Belgian Blonde", category: "Belgian", ogLow: 1.062, ogHigh: 1.075, fgLow: 1.008, fgHigh: 1.018, abvLow: 6.0, abvHigh: 7.5, ibuLow: 15, ibuHigh: 30, srmLow: 4, srmHigh: 7),
        BeerStyle(name: "Belgian Dubbel", category: "Belgian", ogLow: 1.062, ogHigh: 1.075, fgLow: 1.008, fgHigh: 1.018, abvLow: 6.0, abvHigh: 7.6, ibuLow: 15, ibuHigh: 25, srmLow: 10, srmHigh: 17),
        BeerStyle(name: "Belgian Tripel", category: "Belgian", ogLow: 1.075, ogHigh: 1.085, fgLow: 1.008, fgHigh: 1.014, abvLow: 7.5, abvHigh: 9.5, ibuLow: 20, ibuHigh: 40, srmLow: 4.5, srmHigh: 7),
        BeerStyle(name: "Belgian Golden Strong", category: "Belgian", ogLow: 1.070, ogHigh: 1.095, fgLow: 1.005, fgHigh: 1.016, abvLow: 7.5, abvHigh: 10.5, ibuLow: 22, ibuHigh: 35, srmLow: 3, srmHigh: 6),
        BeerStyle(name: "Saison", category: "Belgian", ogLow: 1.048, ogHigh: 1.065, fgLow: 1.002, fgHigh: 1.008, abvLow: 5.0, abvHigh: 7.0, ibuLow: 20, ibuHigh: 35, srmLow: 5, srmHigh: 14),
        // Strong ales & sours
        BeerStyle(name: "American Barleywine", category: "Strong Ale", ogLow: 1.080, ogHigh: 1.120, fgLow: 1.016, fgHigh: 1.030, abvLow: 8.0, abvHigh: 12.0, ibuLow: 50, ibuHigh: 100, srmLow: 10, srmHigh: 19),
        BeerStyle(name: "Gose", category: "Sour", ogLow: 1.036, ogHigh: 1.056, fgLow: 1.006, fgHigh: 1.010, abvLow: 4.2, abvHigh: 4.8, ibuLow: 5, ibuHigh: 12, srmLow: 3, srmHigh: 4),
        BeerStyle(name: "Berliner Weisse", category: "Sour", ogLow: 1.028, ogHigh: 1.032, fgLow: 1.003, fgHigh: 1.006, abvLow: 2.8, abvHigh: 3.8, ibuLow: 3, ibuHigh: 8, srmLow: 2, srmHigh: 3),
        // Other
        BeerStyle(name: "Kölsch-style / Cream Ale", category: "Other", ogLow: 1.042, ogHigh: 1.055, fgLow: 1.006, fgHigh: 1.012, abvLow: 4.2, abvHigh: 5.6, ibuLow: 8, ibuHigh: 20, srmLow: 2.5, srmHigh: 5),
        BeerStyle(name: "California Common", category: "Other", ogLow: 1.048, ogHigh: 1.054, fgLow: 1.011, fgHigh: 1.014, abvLow: 4.5, abvHigh: 5.5, ibuLow: 30, ibuHigh: 45, srmLow: 10, srmHigh: 14),
    ]
}
