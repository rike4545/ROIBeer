import SwiftUI

/// Landing screen for the Advanced tab: a browsable catalog of brewing
/// calculators grouped by purpose.
struct ToolsScreen: View {
    private struct ToolItem: Identifiable {
        var id: String { title }
        let title: String
        let subtitle: String
        let symbol: String
        var tint: Color = AppTheme.gold
        let destination: AnyView
    }

    private struct ToolGroup: Identifiable {
        var id: String { header }
        let header: String
        let items: [ToolItem]
    }

    private var groups: [ToolGroup] {
        [
            ToolGroup(header: L("tools_group_fermentation", "Fermentation & Gravity"), items: [
                ToolItem(title: L("tool_abv", "ABV Calculator"),
                         subtitle: L("tool_abv_sub", "Alcohol, attenuation & calories"),
                         symbol: "percent",
                         destination: AnyView(ABVToolView())),
                ToolItem(title: L("tool_hydrometer", "Hydrometer Temp Correction"),
                         subtitle: L("tool_hydrometer_sub", "Adjust a reading for sample temp"),
                         symbol: "thermometer.medium",
                         destination: AnyView(HydrometerToolView())),
                ToolItem(title: L("tool_refractometer", "Refractometer Correction"),
                         subtitle: L("tool_refractometer_sub", "Brix to gravity during fermentation"),
                         symbol: "eyedropper.halffull",
                         destination: AnyView(RefractometerToolView())),
                ToolItem(title: L("tool_gravity_correction", "Gravity Correction"),
                         subtitle: L("tool_gravity_correction_sub", "Fix a missed OG/FG"),
                         symbol: "slider.horizontal.3",
                         destination: AnyView(GravityCorrectionToolView())),
            ]),
            ToolGroup(header: L("tools_group_recipe", "Recipe & Process"), items: [
                ToolItem(title: L("tool_ibu", "IBU Calculator"),
                         subtitle: L("tool_ibu_sub", "Bitterness (Tinseth)"),
                         symbol: "leaf.fill",
                         tint: AppTheme.hop,
                         destination: AnyView(IBUToolView())),
                ToolItem(title: L("tool_hop_freshness", "Hop Freshness"),
                         subtitle: L("tool_hop_freshness_sub", "Alpha acid over storage"),
                         symbol: "wind",
                         tint: AppTheme.hop,
                         destination: AnyView(HopFreshnessToolView())),
                ToolItem(title: L("tool_carbonation", "Carbonation"),
                         subtitle: L("tool_carbonation_sub", "Priming sugar & keg PSI"),
                         symbol: "bubbles.and.sparkles",
                         destination: AnyView(CarbonationToolView())),
                ToolItem(title: L("tool_strike", "Strike Water Temp"),
                         subtitle: L("tool_strike_sub", "Mash-in water temperature"),
                         symbol: "drop.fill",
                         destination: AnyView(StrikeWaterToolView())),
                ToolItem(title: L("tool_mash_infusion", "Mash Infusion Temp"),
                         subtitle: L("tool_mash_infusion_sub", "Step up a resting mash"),
                         symbol: "flame.fill",
                         destination: AnyView(MashInfusionToolView())),
                ToolItem(title: L("tool_mash_tun", "Mash Tun Calibration"),
                         subtitle: L("tool_mash_tun_sub", "Tun heat capacity"),
                         symbol: "gauge.with.dots.needle.bottom.50percent",
                         destination: AnyView(MashTunCalibrationToolView())),
                ToolItem(title: L("tool_yeast", "Yeast Pitch & Starter"),
                         subtitle: L("tool_yeast_sub", "Pitch rate & starter size"),
                         symbol: "aqi.medium",
                         tint: AppTheme.hop,
                         destination: AnyView(YeastPitchToolView())),
                ToolItem(title: L("tool_color", "Beer Color Converter"),
                         subtitle: L("tool_color_sub", "SRM · EBC · Lovibond"),
                         symbol: "paintpalette.fill",
                         destination: AnyView(BeerColorToolView())),
            ]),
            ToolGroup(header: L("tools_group_reference", "Reference"), items: [
                ToolItem(title: L("tool_style_guide", "Style Guide"),
                         subtitle: L("tool_style_guide_sub", "BJCP 2021 vital stats"),
                         symbol: "books.vertical.fill",
                         tint: AppTheme.hop,
                         destination: AnyView(StyleGuideBrowserView())),
            ]),
            ToolGroup(header: L("tools_group_converters", "Unit Converters"), items: [
                ToolItem(title: L("tool_conv_gravity", "Gravity"),
                         subtitle: L("tool_conv_gravity_sub", "SG · Plato · Brix · points"),
                         symbol: "arrow.left.arrow.right",
                         destination: AnyView(GravityConverterView())),
                ToolItem(title: L("tool_conv_volume", "Volume"),
                         subtitle: L("tool_conv_volume_sub", "L · gal · mL · fl oz · pint"),
                         symbol: "arrow.left.arrow.right",
                         destination: AnyView(LinearConverterView(kind: .volume))),
                ToolItem(title: L("tool_conv_weight", "Weight"),
                         subtitle: L("tool_conv_weight_sub", "kg · g · lb · oz"),
                         symbol: "arrow.left.arrow.right",
                         destination: AnyView(LinearConverterView(kind: .weight))),
                ToolItem(title: L("tool_conv_temp", "Temperature"),
                         subtitle: L("tool_conv_temp_sub", "°C · °F · K"),
                         symbol: "arrow.left.arrow.right",
                         destination: AnyView(TemperatureConverterView())),
                ToolItem(title: L("tool_conv_pressure", "Pressure"),
                         subtitle: L("tool_conv_pressure_sub", "psi · bar · kPa · atm"),
                         symbol: "arrow.left.arrow.right",
                         destination: AnyView(LinearConverterView(kind: .pressure))),
            ]),
        ]
    }

    var body: some View {
        List {
            ForEach(groups) { group in
                Section(group.header) {
                    ForEach(group.items) { item in
                        NavigationLink {
                            item.destination
                        } label: {
                            HStack(spacing: 14) {
                                AppIconBadge(systemName: item.symbol, color: item.tint)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title)
                                        .font(.body.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text(item.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            Section {
                InlineAdMobBanner()
                    .frame(maxWidth: .infinity)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(AppBackground())
        .navigationTitle(L("title_tools", "Advanced"))
    }
}

// MARK: - Localization helper

/// Short helper for tool strings with an English fallback, so untranslated
/// locales show readable text instead of a raw key.
func L(_ key: String, _ fallback: String) -> String {
    NSLocalizedString(key, value: fallback, comment: "")
}

// MARK: - Shared tool building blocks

/// Standard scrolling container with the app background for a single tool.
struct ToolScaffold<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                content
                InlineAdMobBanner()
                    .padding(.top, 8)
            }
            .padding(18)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .background(AppBackground())
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Labeled decimal input row used across the tools.
struct DecimalField: View {
    let title: String
    @Binding var value: Double
    var unit: String? = nil
    var format: FloatingPointFormatStyle<Double> = .number.precision(.fractionLength(0...3))

    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.primary)
            Spacer(minLength: 12)
            TextField("", value: $value, format: format)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(minWidth: 70)
                .fixedSize()
                .foregroundStyle(.primary)
            if let unit {
                Text(unit)
                    .foregroundStyle(.secondary)
                    .frame(minWidth: 28, alignment: .leading)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AppTheme.fieldFill)
        )
    }
}

/// A single result line: caption on the left, emphasized value on the right.
struct ResultRow: View {
    let label: String
    let value: String
    var accent: Bool = false

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(accent ? AppTheme.gold : .primary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}

/// Small helper to format doubles for display.
func fmt(_ value: Double, _ places: Int = 2) -> String {
    String(format: "%.\(places)f", value)
}
