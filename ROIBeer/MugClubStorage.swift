import Foundation

enum MugClubStorage {
    private static let key = "saved_mug_club_entries_v1"
    private static let currentEntryKey = "current_mug_club_entry_v1"

    static func load() -> [MugClubEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let arr = try? JSONDecoder().decode([MugClubEntry].self, from: data) else { return [] }
        return arr
    }

    static func save(_ entries: [MugClubEntry]) {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    static func loadCurrent() -> MugClubEntry? {
        guard let data = UserDefaults.standard.data(forKey: currentEntryKey),
              let entry = try? JSONDecoder().decode(MugClubEntry.self, from: data) else { return nil }
        return entry
    }

    static func saveCurrent(_ entry: MugClubEntry) {
        if let data = try? JSONEncoder().encode(entry) {
            UserDefaults.standard.set(data, forKey: currentEntryKey)
        }
    }
}
