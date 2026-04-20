import SwiftUI

struct EditMugClubView: View {
    @Binding var entry: MugClubEntry
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section(NSLocalizedString("section_basics", comment: "")) {
                TextField(NSLocalizedString("field_club_name", comment: ""), text: $entry.name)
                HStack {
                    Text(NSLocalizedString("field_membership_price", comment: ""))
                    Spacer()
                    TextField("0", value: $entry.membershipPrice, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }
            Section(NSLocalizedString("section_beer", comment: "")) {
                HStack {
                    Text(NSLocalizedString("field_beer_price", comment: ""))
                    Spacer()
                    TextField("0", value: $entry.beerPrice, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                Stepper(value: $entry.numberOfVisits, in: 0...365) {
                    Text(String(format: NSLocalizedString("field_visits_fmt", comment: "%d visits"), entry.numberOfVisits))
                }
                Stepper(value: $entry.annualBeerConsumption, in: 0...10000) {
                    Text(String(format: NSLocalizedString("field_annual_beers_fmt", comment: "%d beers"), entry.annualBeerConsumption))
                }
            }
            Section(NSLocalizedString("section_perks", comment: "")) {
                PerkToggleField(titleKey: "perk_one_off", isOn: $entry.oneDollarOffVisit, captionKey: "perk_one_off_caption")
                PerkToggleField(titleKey: "perk_birthday_beer", isOn: $entry.birthdayBeer)
                PerkToggleField(titleKey: "perk_included_merch", isOn: $entry.includedMerch)

                HStack {
                    Text(NSLocalizedString("field_merch_spend", comment: ""))
                    Spacer()
                    TextField("0", value: Binding(
                        get: { entry.annualMerchSpend ?? 0 },
                        set: { entry.annualMerchSpend = $0 }
                    ), format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                }

                HStack {
                    Text(NSLocalizedString("field_merch_discount_percent", comment: ""))
                    Spacer()
                    TextField("0", value: $entry.merchDiscountPercentage, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }

                HStack {
                    Text(NSLocalizedString("field_extra_ounces", comment: ""))
                    Spacer()
                    TextField("0", value: $entry.extraOunces, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
                Picker(NSLocalizedString("field_unit", comment: ""), selection: $entry.unit) {
                    Text("oz").tag("oz")
                    Text("ml").tag("ml")
                }
                .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
        .navigationTitle(NSLocalizedString("title_edit", comment: ""))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(NSLocalizedString("button_done", comment: "")) { dismiss() }
            }
        }
    }
}
