import Foundation

enum Prayer: String, CaseIterable, Codable, Identifiable {
    case fajr = "Fajr", dhuhr = "Zuhr", asr = "Asr", maghrib = "Maghrib", isha = "Isha"
    var id: String { rawValue }
    var arabic: String {
        switch self {
        case .fajr: return "الفجر"
        case .dhuhr: return "الظهر"
        case .asr: return "العصر"
        case .maghrib: return "المغرب"
        case .isha: return "العشاء"
        }
    }
    var timeOfDay: String {
        switch self {
        case .fajr: return "Dawn"
        case .dhuhr: return "Midday"
        case .asr: return "Afternoon"
        case .maghrib: return "Sunset"
        case .isha: return "Night"
        }
    }
    var icon: String {
        switch self {
        case .fajr: return "sun.horizon"
        case .dhuhr: return "sun.max"
        case .asr: return "sun.min"
        case .maghrib: return "sunset"
        case .isha: return "moon.stars"
        }
    }
}

enum PrayerStatus: String, Codable, CaseIterable {
    case unmarked, prayed, missed, excused
    var label: String {
        switch self {
        case .unmarked: return "Not logged"
        case .prayed: return "Prayed"
        case .missed: return "Missed"
        case .excused: return "Excused"
        }
    }
}

struct PrayerLog: Codable, Equatable {
    var days: [String: [String: PrayerStatus]] = [:]
    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = .current
        return c
    }
    static func key(_ date: Date, calendar: Calendar = calendar) -> String {
        let p = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", p.year ?? 0, p.month ?? 0, p.day ?? 0)
    }
    func status(_ prayer: Prayer, on date: Date) -> PrayerStatus {
        days[Self.key(date)]?[prayer.rawValue] ?? .unmarked
    }
    mutating func set(_ prayer: Prayer, on date: Date, to status: PrayerStatus) {
        let key = Self.key(date)
        if status == .unmarked {
            days[key]?.removeValue(forKey: prayer.rawValue)
            if days[key]?.isEmpty == true { days.removeValue(forKey: key) }
        } else {
            days[key, default: [:]][prayer.rawValue] = status
        }
    }
    func count(_ status: PrayerStatus, on date: Date) -> Int {
        Prayer.allCases.filter { self.status($0, on: date) == status }.count
    }
    func week(ending date: Date) -> [Date] {
        let day = Self.calendar.startOfDay(for: date)
        return (0..<7).reversed().compactMap { Self.calendar.date(byAdding: .day, value: -$0, to: day) }
    }
    func total(_ status: PrayerStatus, in dates: [Date]) -> Int {
        dates.reduce(0) { $0 + count(status, on: $1) }
    }
}
