import SwiftUI

// MARK: - Gravity correction

struct GravityCorrectionToolView: View {
    @State private var current: Double = 1.040
    @State private var target: Double = 1.050
    @State private var volumeL: Double = 20

    private var r: BrewingMath.GravityCorrection {
        BrewingMath.gravityCorrection(currentSG: current, targetSG: target, volumeL: volumeL)
    }

    var body: some View {
        ToolScaffold(title: L("tool_gravity_correction", "Gravity Correction")) {
            AppCard(title: L("tools_input", "Batch")) {
                DecimalField(title: L("gc_current", "Current gravity"), value: $current,
                             format: .number.precision(.fractionLength(3)))
                DecimalField(title: L("gc_target", "Target gravity"), value: $target,
                             format: .number.precision(.fractionLength(3)))
                DecimalField(title: L("gc_volume", "Batch volume"), value: $volumeL, unit: "L")
            }
            if r.deltaPoints > 0 {
                AppCard(title: L("gc_raise", "Raise gravity — add extract")) {
                    ResultRow(label: L("gc_dme", "Dry malt extract (DME)"), value: "\(fmt(r.dmeGrams, 0)) g", accent: true)
                    ResultRow(label: L("gc_lme", "Liquid malt extract (LME)"), value: "\(fmt(r.lmeGrams, 0)) g")
                    ResultRow(label: L("gc_sugar", "Simple sugar"), value: "\(fmt(r.sugarGrams, 0)) g")
                    Divider()
                    ResultRow(label: L("gc_boiloff", "…or boil off"), value: "\(fmt(r.boilOffLiters, 1)) L")
                }
            } else if r.deltaPoints < 0 {
                AppCard(title: L("gc_lower", "Lower gravity — dilute")) {
                    ResultRow(label: L("gc_water", "Add water"), value: "\(fmt(r.waterToAddLiters, 1)) L", accent: true)
                }
            } else {
                AppCard(title: L("tools_result", "Result")) {
                    Text(L("gc_ontarget", "Already on target — no correction needed."))
                        .foregroundStyle(.secondary)
                }
            }
            ToolNote(L("gc_note", "Extract amounts assume typical yields (DME ≈ 44, LME ≈ 37, sugar ≈ 46 PPG). Add sugar sparingly to keep body."))
        }
    }
}

// MARK: - Mash infusion temperature

struct MashInfusionToolView: View {
    @State private var current: Double = 40
    @State private var target: Double = 67
    @State private var grain: Double = 5
    @State private var waterInMash: Double = 13
    @State private var infusionTemp: Double = 100
    @State private var metric: Bool = true

    private var water: Double {
        BrewingMath.mashInfusionWater(currentTemp: current, targetTemp: target,
                                      grainWeight: grain, waterInMash: waterInMash,
                                      infusionTemp: infusionTemp, metric: metric)
    }

    var body: some View {
        ToolScaffold(title: L("tool_mash_infusion", "Mash Infusion Temp")) {
            AppCard(title: L("tools_input", "Mash")) {
                Picker(L("strike_units", "Units"), selection: $metric) {
                    Text(L("strike_imperial", "°F · qt/lb")).tag(false)
                    Text(L("strike_metric", "°C · L/kg")).tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: metric) { _, m in
                    if m { current = 40; target = 67; grain = 5; waterInMash = 13; infusionTemp = 100 }
                    else { current = 104; target = 152; grain = 11; waterInMash = 14; infusionTemp = 212 }
                }
                DecimalField(title: L("mi_current", "Current mash temp"), value: $current, unit: metric ? "°C" : "°F")
                DecimalField(title: L("mi_target", "Target rest temp"), value: $target, unit: metric ? "°C" : "°F")
                DecimalField(title: L("mi_grain", "Grain weight"), value: $grain, unit: metric ? "kg" : "lb")
                DecimalField(title: L("mi_water", "Water in mash"), value: $waterInMash, unit: metric ? "L" : "qt")
                DecimalField(title: L("mi_infusion", "Infusion water temp"), value: $infusionTemp, unit: metric ? "°C" : "°F")
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("mi_add", "Boiling water to add"),
                          value: "\(fmt(water, 2)) \(metric ? "L" : "qt")", accent: true)
            }
            ToolNote(L("mi_note", "Add this much near-boiling water and stir to step the mash up to the target rest temperature."))
        }
    }
}

// MARK: - Mash tun calibration

struct MashTunCalibrationToolView: View {
    @State private var waterVolume: Double = 10
    @State private var waterTemp: Double = 70
    @State private var tunTemp: Double = 20
    @State private var equilibrium: Double = 66
    @State private var metric: Bool = true

    private var equiv: Double {
        BrewingMath.mashTunEquivalentWater(waterVolume: waterVolume, waterTemp: waterTemp,
                                           tunTemp: tunTemp, equilibriumTemp: equilibrium)
    }

    var body: some View {
        ToolScaffold(title: L("tool_mash_tun", "Mash Tun Calibration")) {
            AppCard(title: L("tools_input", "Test pour")) {
                Picker(L("strike_units", "Units"), selection: $metric) {
                    Text("°F · gal").tag(false)
                    Text("°C · L").tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: metric) { _, m in
                    if m { waterVolume = 10; waterTemp = 70; tunTemp = 20; equilibrium = 66 }
                    else { waterVolume = 2.5; waterTemp = 158; tunTemp = 68; equilibrium = 150 }
                }
                DecimalField(title: L("mt_volume", "Water added"), value: $waterVolume, unit: metric ? "L" : "gal")
                DecimalField(title: L("mt_watertemp", "Water temp"), value: $waterTemp, unit: metric ? "°C" : "°F")
                DecimalField(title: L("mt_tuntemp", "Tun temp (before)"), value: $tunTemp, unit: metric ? "°C" : "°F")
                DecimalField(title: L("mt_equil", "Settled temp"), value: $equilibrium, unit: metric ? "°C" : "°F")
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("mt_equiv", "Equivalent water"),
                          value: "\(fmt(equiv, 2)) \(metric ? "L" : "gal")", accent: true)
            }
            ToolNote(L("mt_note", "This is your tun's heat capacity as a volume of water — add it to 'water in mash' in the strike/infusion tools for accuracy."))
        }
    }
}

// MARK: - Hop freshness

struct HopFreshnessToolView: View {
    @State private var initialAlpha: Double = 6.5
    @State private var ageMonths: Double = 6
    @State private var lossRate: Double = 30
    @State private var storage: Int = 1     // 0 room, 1 fridge, 2 freezer
    @State private var packaging: Int = 2   // 0 poor, 1 good, 2 excellent

    private var tempFactor: Double { [1.0, 0.375, 0.125][storage] }
    private var pkgFactor: Double { [1.0, 0.75, 0.5][packaging] }

    private var r: BrewingMath.HopFreshnessResult {
        BrewingMath.hopFreshness(initialAlpha: initialAlpha, ageMonths: ageMonths,
                                 lossRatePer6MonthsRoom: lossRate,
                                 temperatureFactor: tempFactor, packagingFactor: pkgFactor)
    }

    var body: some View {
        ToolScaffold(title: L("tool_hop_freshness", "Hop Freshness")) {
            AppCard(title: L("tools_input", "Storage")) {
                DecimalField(title: L("hf_alpha", "Original alpha acid"), value: $initialAlpha, unit: "%",
                             format: .number.precision(.fractionLength(0...2)))
                DecimalField(title: L("hf_age", "Age"), value: $ageMonths, unit: L("hf_months", "months"),
                             format: .number.precision(.fractionLength(0...1)))
                DecimalField(title: L("hf_loss", "Loss per 6 mo (room)"), value: $lossRate, unit: "%",
                             format: .number.precision(.fractionLength(0)))
                Picker(L("hf_storage", "Storage"), selection: $storage) {
                    Text(L("hf_room", "Room")).tag(0)
                    Text(L("hf_fridge", "Fridge")).tag(1)
                    Text(L("hf_freezer", "Freezer")).tag(2)
                }
                .pickerStyle(.segmented)
                Picker(L("hf_packaging", "Packaging"), selection: $packaging) {
                    Text(L("hf_poor", "Open")).tag(0)
                    Text(L("hf_good", "Sealed")).tag(1)
                    Text(L("hf_excellent", "Vacuum")).tag(2)
                }
                .pickerStyle(.segmented)
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("hf_remaining", "Alpha remaining"), value: "\(fmt(r.remainingPercent, 0))%", accent: true)
                ResultRow(label: L("hf_current", "Adjusted alpha acid"), value: "\(fmt(r.currentAlpha, 2))%")
            }
            ToolNote(L("hf_note", "Storage stability varies by variety (noble hops degrade faster). Cold, oxygen-free storage dramatically slows loss."))
        }
    }
}

// MARK: - Yeast pitch rate & starter

struct YeastPitchToolView: View {
    @State private var volumeL: Double = 20
    @State private var gravity: Double = 1.050
    @State private var rate: Int = 0        // ale / lager / custom
    @State private var customRate: Double = 0.75
    @State private var packs: Double = 1
    @State private var cellsPerPack: Double = 100
    @State private var viability: Double = 90

    private var pitchRate: Double { [0.75, 1.5, customRate][rate] }

    private var r: BrewingMath.YeastPitchResult {
        BrewingMath.yeastPitch(volumeL: volumeL, gravitySG: gravity, pitchRate: pitchRate,
                               packs: packs, cellsPerPackBillion: cellsPerPack, viability: viability / 100.0)
    }

    var body: some View {
        ToolScaffold(title: L("tool_yeast", "Yeast Pitch & Starter")) {
            AppCard(title: L("tools_input", "Batch")) {
                DecimalField(title: L("yp_volume", "Batch volume"), value: $volumeL, unit: "L")
                DecimalField(title: L("yp_gravity", "Original gravity"), value: $gravity,
                             format: .number.precision(.fractionLength(3)))
                Picker(L("yp_style", "Pitch rate"), selection: $rate) {
                    Text(L("yp_ale", "Ale")).tag(0)
                    Text(L("yp_lager", "Lager")).tag(1)
                    Text(L("yp_custom", "Custom")).tag(2)
                }
                .pickerStyle(.segmented)
                if rate == 2 {
                    DecimalField(title: L("yp_rate", "Cells / mL / °P"), value: $customRate,
                                 format: .number.precision(.fractionLength(0...2)))
                }
            }
            AppCard(title: L("yp_yeast", "Yeast on hand")) {
                DecimalField(title: L("yp_packs", "Packs / pouches"), value: $packs,
                             format: .number.precision(.fractionLength(0...1)))
                DecimalField(title: L("yp_cells", "Cells per pack"), value: $cellsPerPack, unit: "B",
                             format: .number.precision(.fractionLength(0)))
                DecimalField(title: L("yp_viability", "Viability"), value: $viability, unit: "%",
                             format: .number.precision(.fractionLength(0)))
            }
            AppCard(title: L("tools_result", "Result")) {
                ResultRow(label: L("yp_needed", "Cells needed"), value: "\(fmt(r.cellsNeededBillion, 0)) B", accent: true)
                ResultRow(label: L("yp_available", "Cells available"), value: "\(fmt(r.cellsAvailableBillion, 0)) B")
                ResultRow(label: L("yp_packsneeded", "Fresh packs needed"), value: fmt(r.packsNeeded, 1))
                if r.starterLiters > 0.05 {
                    ResultRow(label: L("yp_starter", "Suggested starter"), value: "\(fmt(r.starterLiters, 1)) L")
                }
            }
            ToolNote(L("yp_note", "Ale ≈ 0.75, lager ≈ 1.5 million cells/mL/°P. Starter estimate assumes ~100 B growth per liter on a stir plate."))
        }
    }
}

// MARK: - Style guide browser

struct StyleGuideBrowserView: View {
    @State private var query: String = ""

    private var filtered: [BeerStyle] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        if q.isEmpty { return BeerStyleData.styles }
        return BeerStyleData.styles.filter {
            $0.name.lowercased().contains(q) || $0.category.lowercased().contains(q)
        }
    }

    private var grouped: [(String, [BeerStyle])] {
        let dict = Dictionary(grouping: filtered, by: { $0.category })
        return dict.sorted { $0.key < $1.key }
    }

    var body: some View {
        List {
            ForEach(grouped, id: \.0) { category, styles in
                Section(category) {
                    ForEach(styles) { style in
                        NavigationLink {
                            StyleDetailView(style: style)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(style.name)
                                    .font(.body.weight(.semibold))
                                Text(String(format: L("style_summary_fmt", "%.1f–%.1f%% ABV · %d–%d IBU"),
                                            style.abvLow, style.abvHigh, style.ibuLow, style.ibuHigh))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(AppBackground())
        .navigationTitle(L("tool_style_guide", "Style Guide"))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: L("style_search", "Search styles"))
    }
}

private struct StyleDetailView: View {
    let style: BeerStyle

    var body: some View {
        ToolScaffold(title: style.name) {
            AppCard(title: style.category) {
                statRow(L("style_og", "Original Gravity"), fmt(style.ogLow, 3), fmt(style.ogHigh, 3))
                statRow(L("style_fg", "Final Gravity"), fmt(style.fgLow, 3), fmt(style.fgHigh, 3))
                statRow(L("style_abv", "ABV"), "\(fmt(style.abvLow, 1))%", "\(fmt(style.abvHigh, 1))%")
                statRow(L("style_ibu", "IBU"), "\(style.ibuLow)", "\(style.ibuHigh)")
                statRow(L("style_srm", "SRM"), fmt(style.srmLow, 1), fmt(style.srmHigh, 1))
            }
            HStack(spacing: 10) {
                colorSwatch(style.srmLow)
                colorSwatch((style.srmLow + style.srmHigh) / 2)
                colorSwatch(style.srmHigh)
            }
            ToolNote(L("style_note", "Vital statistics from the BJCP 2021 guidelines. Ranges are guidance, not strict limits."))
        }
    }

    private func statRow(_ label: String, _ low: String, _ high: String) -> some View {
        HStack {
            Text(label).font(.subheadline).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text("\(low) – \(high)")
                .font(.body.weight(.semibold)).monospacedDigit()
        }
    }

    private func colorSwatch(_ srm: Double) -> some View {
        RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(srmColor(srm))
            .frame(height: 44)
            .frame(maxWidth: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(.white.opacity(0.15))
            )
            .overlay(Text("SRM \(fmt(srm, 0))").font(.caption2).foregroundStyle(srm > 20 ? .white : .black))
    }
}
