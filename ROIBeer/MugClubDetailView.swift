import SwiftUI

struct MugClubDetailView: View {
    let entry: MugClubEntry
    var body: some View {
        ROIBreakdownView(entry: entry)
    }
}
