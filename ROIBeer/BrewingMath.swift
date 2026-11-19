import Foundation

/// Pure brewing calculations used by the Advanced tools tab.
/// Formulas follow widely-published homebrewing references (Palmer, Tinseth,
/// Sean Terrill's refractometer model, standard keg-carbonation regression).
/// Everything here is deterministic and side-effect free so it is easy to reason
/// about and unit test.
enum BrewingMath {

    // MARK: - Gravity conversions

    /// Convert specific gravity (SG) to degrees Plato using the standard cubic.
    static func plato(fromSG sg: Double) -> Double {
        (-616.868) + (1111.14 * sg) - (630.272 * sg * sg) + (135.997 * sg * sg * sg)
    }

    /// Convert degrees Plato to specific gravity.
    static func sg(fromPlato plato: Double) -> Double {
        1.0 + (plato / (258.6 - ((plato / 258.2) * 227.1)))
    }

    /// Gravity points, e.g. 1.048 -> 48.
    static func points(fromSG sg: Double) -> Double { (sg - 1.0) * 1000.0 }

    static func sg(fromPoints points: Double) -> Double { 1.0 + points / 1000.0 }

    // MARK: - ABV

    struct ABVResult {
        let abv: Double            // % alcohol by volume (advanced formula)
        let abvSimple: Double      // % using the common (OG-FG)*131.25
        let attenuation: Double    // apparent attenuation, %
        let calories: Double       // per 12 oz (355 ml) serving
    }

    /// Alcohol by volume plus apparent attenuation and calories.
    /// `og`/`fg` are specific gravities (e.g. 1.050, 1.010).
    static func abv(og: Double, fg: Double) -> ABVResult {
        let abvSimple = (og - fg) * 131.25

        // Advanced ABV via real extract (matches most brewing calculators).
        let oe = plato(fromSG: og)                 // original extract, °P
        let ae = plato(fromSG: fg)                 // apparent extract, °P
        let q = 0.22 + 0.001 * oe                  // attenuation coefficient
        let re = (q * oe + ae) / (1.0 + q)         // real extract, °P
        let abw = (oe - re) / (2.0665 - 0.010665 * oe)   // alcohol by weight, %
        let abv = abw * (fg / 0.794)

        let attenuation = og > 1.0 ? (og - fg) / (og - 1.0) * 100.0 : 0

        // Calories per 12 oz (355 ml): standard alcohol + carbohydrate estimate.
        let calories = ((6.9 * abw) + 4.0 * (re - 0.1)) * fg * 3.55

        return ABVResult(
            abv: max(abv, 0),
            abvSimple: max(abvSimple, 0),
            attenuation: max(attenuation, 0),
            calories: max(calories, 0)
        )
    }

    // MARK: - Hydrometer temperature correction

    /// Correct a hydrometer reading taken at a temperature other than the
    /// instrument's calibration temperature. All temperatures in °F.
    static func hydrometerCorrected(measuredSG: Double, sampleTempF: Double, calibrationTempF: Double) -> Double {
        func factor(_ t: Double) -> Double {
            1.00130346
            - 0.000134722124 * t
            + 0.00000204052596 * t * t
            - 0.00000000232820948 * t * t * t
        }
        return measuredSG * (factor(sampleTempF) / factor(calibrationTempF))
    }

    // MARK: - Refractometer correction

    struct RefractometerResult {
        let og: Double   // original gravity from the initial Brix reading
        let fg: Double    // estimated final/current gravity (alcohol corrected)
        let abv: Double
    }

    /// Estimate gravity from refractometer Brix readings, correcting for the
    /// alcohol that skews readings during fermentation (Sean Terrill cubic model).
    /// `wcf` is the wort correction factor (typically ~1.04).
    static func refractometer(initialBrix: Double, currentBrix: Double, wcf: Double = 1.04) -> RefractometerResult {
        let bi = initialBrix / wcf
        let bf = currentBrix / wcf

        let og = 1.0 + (bi / (258.6 - (bi / 258.2) * 227.1))

        let fg = 1.0
            - 0.0044993 * bi
            + 0.011774  * bf
            + 0.00027581 * bi * bi
            - 0.0012717  * bf * bf
            - 0.0000072800 * bi * bi * bi
            + 0.0000063293 * bf * bf * bf

        let abv = abv(og: og, fg: fg).abv
        return RefractometerResult(og: og, fg: fg, abv: abv)
    }

    // MARK: - Carbonation

    /// Residual dissolved CO2 (volumes) in beer at a given temperature (°F),
    /// used as the baseline before priming or force-carbonating.
    static func residualCO2Volumes(tempF: Double) -> Double {
        3.0378 - (0.050062 * tempF) + (0.00026555 * tempF * tempF)
    }

    struct PrimingResult {
        let co2ToAddVolumes: Double
        let cornSugarGrams: Double     // dextrose monohydrate
        let tableSugarGrams: Double    // sucrose
    }

    /// Priming sugar needed to reach a target carbonation.
    /// `beerVolumeL` in liters, `highestTempF` = warmest temp the beer reached,
    /// `targetVolumes` = desired CO2 volumes.
    static func priming(beerVolumeL: Double, highestTempF: Double, targetVolumes: Double) -> PrimingResult {
        let residual = residualCO2Volumes(tempF: highestTempF)
        let addVolumes = max(targetVolumes - residual, 0)
        // 1 volume of CO2 dissolved in 1 L of beer weighs ~1.96 g.
        let co2Grams = addVolumes * beerVolumeL * 1.96
        // Fermentable CO2 yield: dextrose ~0.44 g CO2/g, sucrose ~0.51 g CO2/g.
        return PrimingResult(
            co2ToAddVolumes: addVolumes,
            cornSugarGrams: co2Grams / 0.44,
            tableSugarGrams: co2Grams / 0.51
        )
    }

    /// Keg head pressure (psi) to force-carbonate to `targetVolumes` at `tempF`.
    /// Standard regression used by common carbonation charts.
    static func forceCarbonationPSI(tempF: Double, targetVolumes v: Double) -> Double {
        let psi = -16.6999
            - 0.0101059 * tempF
            + 0.00116512 * tempF * tempF
            + 0.173354 * tempF * v
            + 4.24267 * v
            - 0.0684226 * v * v
        return max(psi, 0)
    }

    // MARK: - Strike water temperature

    /// Strike (mash-in) water temperature.
    /// `ratio` is water-to-grain; use L/kg with metric, qt/lb with imperial.
    /// Grain specific-heat constant: 0.41 (metric) / 0.20 (imperial).
    static func strikeWaterTemp(targetMashTemp: Double, grainTemp: Double, ratio: Double, metric: Bool) -> Double {
        guard ratio > 0 else { return targetMashTemp }
        let c = metric ? 0.41 : 0.20
        return (c / ratio) * (targetMashTemp - grainTemp) + targetMashTemp
    }

    // MARK: - IBU (Tinseth)

    struct HopAddition: Identifiable, Hashable {
        var id = UUID()
        var grams: Double
        var alphaAcidPercent: Double
        var boilMinutes: Double
    }

    /// Tinseth utilization for a single addition given boil gravity and time.
    static func tinsethUtilization(boilGravity: Double, minutes: Double) -> Double {
        let bignessFactor = 1.65 * pow(0.000125, boilGravity - 1.0)
        let boilTimeFactor = (1.0 - exp(-0.04 * minutes)) / 4.15
        return bignessFactor * boilTimeFactor
    }

    /// Total IBU across all additions (Tinseth). `volumeL` is post-boil volume.
    static func ibuTinseth(additions: [HopAddition], boilGravity: Double, volumeL: Double) -> Double {
        guard volumeL > 0 else { return 0 }
        return additions.reduce(0) { total, hop in
            let u = tinsethUtilization(boilGravity: boilGravity, minutes: hop.boilMinutes)
            let mgPerL = (hop.alphaAcidPercent / 100.0 * hop.grams * 1000.0) / volumeL
            return total + u * mgPerL
        }
    }

    // MARK: - Beer color

    static func srm(fromEBC ebc: Double) -> Double { ebc / 1.97 }
    static func ebc(fromSRM srm: Double) -> Double { srm * 1.97 }

    /// Lovibond (°L) from SRM using the Morey relationship.
    static func lovibond(fromSRM srm: Double) -> Double {
        guard srm > 0 else { return 0 }
        return pow(srm / 1.4922, 1.0 / 0.6859)
    }

    static func srm(fromLovibond l: Double) -> Double {
        1.4922 * pow(l, 0.6859)
    }

    // MARK: - Gravity correction

    struct GravityCorrection {
        let deltaPoints: Double     // target − current, in gravity points
        let dmeGrams: Double        // dry malt extract to add (raise)
        let lmeGrams: Double        // liquid malt extract to add (raise)
        let sugarGrams: Double      // simple sugar to add (raise)
        let boilOffLiters: Double   // volume to evaporate (raise)
        let waterToAddLiters: Double // dilution water (lower)
    }

    /// Fix a missed gravity for a fixed batch. When the target is higher we
    /// suggest extract additions or boil-off; when lower we suggest dilution.
    /// Factors convert "points × liters" to grams for each fermentable
    /// (DME ≈ 44, LME ≈ 37, sugar ≈ 46 points·gal/lb).
    static func gravityCorrection(currentSG: Double, targetSG: Double, volumeL: Double) -> GravityCorrection {
        let cur = points(fromSG: currentSG)
        let tgt = points(fromSG: targetSG)
        let delta = tgt - cur

        // grams = deltaPoints × volumeL × (453.592 / (3.78541 × PPG))
        func grams(ppg: Double) -> Double {
            guard delta > 0 else { return 0 }
            return delta * volumeL * (453.59237 / (3.785411784 * ppg))
        }

        // Raising by boiling off: finalVol = vol × cur/tgt.
        let boilOff = (delta > 0 && tgt > 0) ? max(volumeL - volumeL * cur / tgt, 0) : 0
        // Lowering by dilution: finalVol = vol × cur/tgt.
        let dilution = (delta < 0 && tgt > 0) ? max(volumeL * cur / tgt - volumeL, 0) : 0

        return GravityCorrection(
            deltaPoints: delta,
            dmeGrams: grams(ppg: 44),
            lmeGrams: grams(ppg: 37),
            sugarGrams: grams(ppg: 46),
            boilOffLiters: boilOff,
            waterToAddLiters: dilution
        )
    }

    // MARK: - Mash infusion

    /// Liters of infusion water (usually boiling) to add to a resting mash to
    /// raise it from `currentTemp` to `targetTemp`.
    /// Metric uses 0.41 grain heat capacity and Tw = 100 °C by default;
    /// imperial uses 0.20 and Tw = 212 °F.
    static func mashInfusionWater(currentTemp: Double, targetTemp: Double, grainWeight: Double,
                                  waterInMash: Double, infusionTemp: Double, metric: Bool) -> Double {
        let c = metric ? 0.41 : 0.20
        let denom = infusionTemp - targetTemp
        guard denom != 0 else { return 0 }
        let addition = (targetTemp - currentTemp) * (c * grainWeight + waterInMash) / denom
        return max(addition, 0)
    }

    // MARK: - Mash tun calibration

    /// Heat capacity of a mash tun expressed as an equivalent volume of water.
    /// Pour `waterVolume` at `waterTemp` into a tun sitting at `tunTemp`; when it
    /// settles at `equilibriumTemp`, the tun behaves like this much extra water.
    static func mashTunEquivalentWater(waterVolume: Double, waterTemp: Double,
                                       tunTemp: Double, equilibriumTemp: Double) -> Double {
        let denom = equilibriumTemp - tunTemp
        guard denom != 0 else { return 0 }
        return max(waterVolume * (waterTemp - equilibriumTemp) / denom, 0)
    }

    // MARK: - Hop freshness

    struct HopFreshnessResult {
        let remainingPercent: Double   // fraction of original alpha remaining (%)
        let currentAlpha: Double       // adjusted alpha acid %
    }

    /// Alpha-acid degradation over storage using an exponential decay model.
    /// `lossRatePer6MonthsRoom` is the variety's storage stability (percent of
    /// alpha lost after 6 months at ~20 °C, typically 15–35). `temperatureFactor`
    /// and `packagingFactor` scale the rate (colder / better sealed = smaller).
    static func hopFreshness(initialAlpha: Double, ageMonths: Double,
                             lossRatePer6MonthsRoom: Double,
                             temperatureFactor: Double, packagingFactor: Double) -> HopFreshnessResult {
        let loss = min(max(lossRatePer6MonthsRoom / 100.0, 0), 0.99)
        // Daily decay constant so that 6 months at room temp loses `loss`.
        let kPer6Mo = -log(1.0 - loss)
        let k = kPer6Mo * temperatureFactor * packagingFactor * (ageMonths / 6.0)
        let fraction = exp(-k)
        return HopFreshnessResult(
            remainingPercent: fraction * 100.0,
            currentAlpha: initialAlpha * fraction
        )
    }

    // MARK: - Yeast pitch rate & starter

    struct YeastPitchResult {
        let cellsNeededBillion: Double
        let cellsAvailableBillion: Double
        let packsNeeded: Double
        let starterLiters: Double     // recommended starter to close any gap (estimate)
    }

    /// Cells needed and packs required for a given batch.
    /// `pitchRate` is million cells / mL / °Plato (ale ≈ 0.75, lager ≈ 1.5).
    /// `cellsPerPackBillion` is the fresh cell count of one pack/pouch.
    /// `viability` (0–1) accounts for age. Starter estimate assumes a stir plate
    /// grows roughly 100 billion cells per liter.
    static func yeastPitch(volumeL: Double, gravitySG: Double, pitchRate: Double,
                           packs: Double, cellsPerPackBillion: Double, viability: Double) -> YeastPitchResult {
        let plato = self.plato(fromSG: gravitySG)
        let needed = pitchRate * volumeL * plato          // billions (see ABV note)
        let available = packs * cellsPerPackBillion * max(min(viability, 1), 0)
        let packsNeeded = cellsPerPackBillion > 0 ? needed / cellsPerPackBillion : 0
        let gap = max(needed - available, 0)
        let starter = gap / 100.0                          // ~100B growth per liter
        return YeastPitchResult(
            cellsNeededBillion: max(needed, 0),
            cellsAvailableBillion: max(available, 0),
            packsNeeded: max(packsNeeded, 0),
            starterLiters: starter
        )
    }
}
