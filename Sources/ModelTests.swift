import Foundation
@main struct ModelTests {
    static func main() throws {
        let cal = PrayerLog.calendar
        let today = cal.startOfDay(for: Date())
        let yesterday = cal.date(byAdding: .day, value: -1, to: today)!
        var log = PrayerLog()
        precondition(log.count(.unmarked, on: today) == 5)
        log.set(.fajr, on: today, to: .prayed)
        log.set(.dhuhr, on: yesterday, to: .missed)
        log.set(.asr, on: today, to: .excused)
        precondition(log.count(.prayed, on: today) == 1)
        precondition(log.count(.missed, on: today) == 0)
        precondition(log.count(.excused, on: today) == 1)
        precondition(log.count(.missed, on: yesterday) == 1)
        let bytes = try JSONEncoder().encode(log)
        let restored = try JSONDecoder().decode(PrayerLog.self, from: bytes)
        precondition(restored == log)
        precondition(log.week(ending: today).count == 7)
        precondition(log.total(.missed, in: log.week(ending: today)) == 1)
        log.set(.fajr, on: today, to: .unmarked)
        precondition(log.count(.prayed, on: today) == 0)
        precondition(log.status(.asr, on: today) == .excused)
        print("PASS: default, mark/unmark, independent dates, missed/excused, JSON round-trip, seven-day totals")
    }
}
