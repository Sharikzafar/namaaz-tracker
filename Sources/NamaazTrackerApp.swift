import SwiftUI
import AppKit
import Combine

private let paper = Color(red: 0.965, green: 0.956, blue: 0.930)
private let ink = Color(red: 0.10, green: 0.18, blue: 0.15)
private let forest = Color(red: 0.11, green: 0.30, blue: 0.23)
private let soft = Color(red: 0.88, green: 0.91, blue: 0.86)
private let muted = Color(red: 0.34, green: 0.40, blue: 0.36)
private let line = Color(red: 0.86, green: 0.86, blue: 0.81)
private let amber = Color(red: 0.64, green: 0.32, blue: 0.15)

@MainActor
final class LogStore: ObservableObject {
    @Published private(set) var log = PrayerLog()
    @Published var selected = PrayerLog.calendar.startOfDay(for: Date())
    @Published var now = Date()
    @Published var followToday = true
    @Published private(set) var errorMessage: String?
    private let storage: UserDefaults
    private let key = "namaaz.prayerLog.v1"
    init(storage: UserDefaults = .standard) {
        self.storage = storage
        if let data = storage.data(forKey: key) {
            do { log = try JSONDecoder().decode(PrayerLog.self, from: data) }
            catch { errorMessage = "Saved history could not be read. No existing data was overwritten." }
        }
    }
    func set(_ prayer: Prayer, on date: Date, to status: PrayerStatus) {
        guard errorMessage == nil else { return }
        guard date <= Date() || PrayerLog.calendar.isDateInToday(date) else { return }
        var next = log
        next.set(prayer, on: date, to: status)
        do {
            let bytes = try JSONEncoder().encode(next)
            storage.set(bytes, forKey: key)
            log = next
        } catch { errorMessage = "This change could not be saved." }
    }
}

@main struct NamaazTrackerApp: App {
    @StateObject private var store = LogStore()
    var body: some Scene {
        WindowGroup("Namaaz Tracker") {
            TrackerView(store: store)
                .frame(minWidth: 840, minHeight: 620)
                .preferredColorScheme(.light)
        }
        .defaultSize(width: 900, height: 660)
        .windowResizability(.contentMinSize)
        .commands { CommandGroup(replacing: .newItem) {} }
    }
}

struct TrackerView: View {
    @ObservedObject var store: LogStore
    private var selected: Date { get { store.selected } nonmutating set { store.selected = newValue } }
    private var now: Date { get { store.now } nonmutating set { store.now = newValue } }
    private var followToday: Bool { get { store.followToday } nonmutating set { store.followToday = newValue } }
    private let tick = Timer.publish(every: 30, on: .main, in: .common).autoconnect()
    private var cal: Calendar { PrayerLog.calendar }
    private var today: Date { cal.startOfDay(for: now) }
    private var isToday: Bool { cal.isDate(selected, inSameDayAs: today) }
    private var prayed: Int { store.log.count(.prayed, on: selected) }
    private var excused: Int { store.log.count(.excused, on: selected) }
    private var missed: Int { store.log.count(.missed, on: selected) }
    private var dates: [Date] { store.log.week(ending: today) }
    private var dateTitle: String { selected.formatted(.dateTime.weekday(.wide).month(.wide).day().year()) }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Rectangle().fill(line).frame(height: 1)
            HStack(alignment: .top, spacing: 0) {
                daily.padding(26).frame(minWidth: 480, maxWidth: .infinity, alignment: .topLeading)
                Rectangle().fill(line).frame(width: 1)
                sidebar.padding(24).frame(width: 310, alignment: .topLeading).background(Color.white.opacity(0.33))
            }
            Spacer(minLength: 0)
            Rectangle().fill(line).frame(height: 1)
            HStack {
                Image(systemName: "lock.shield").font(.system(size: 12, weight: .medium))
                Text("Private by design. Your prayer log stays on this Mac.")
                Spacer()
                Text("Namaaz • 1.0")
            }.font(.system(size: 11)).foregroundStyle(muted).padding(.horizontal, 26).padding(.vertical, 12)
        }
        .background(paper).foregroundStyle(ink)
        .onReceive(tick) { t in 
            let oldToday = today; now = t
            if followToday && !cal.isDate(oldToday, inSameDayAs: today) { selected = today }
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(forest).frame(width: 42, height: 42)
                Image(systemName: "moon.stars.fill").font(.system(size: 21, weight: .medium)).foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Namaaz").font(.system(size: 25, weight: .semibold, design: .serif))
                Text("Your personal prayer journal").font(.system(size: 12)).foregroundStyle(muted)
            }
            Spacer()
            Button { selected = today; followToday = true } label: {
                HStack(spacing: 6) { Image(systemName: "calendar"); Text("Today") }
                    .font(.system(size: 12, weight: .semibold))
                    .padding(.horizontal, 14).padding(.vertical, 9)
                    .background(soft, in: Capsule())
            }.buttonStyle(.plain).accessibilityLabel("Go to today").disabled(isToday).opacity(isToday ? 0.65 : 1)
        }.padding(.horizontal, 26).padding(.vertical, 19)
    }

    private var daily: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(isToday ? "Today’s prayers" : "Prayer log").font(.system(size: 27, weight: .semibold, design: .serif))
                    Text(dateTitle).font(.system(size: 13)).foregroundStyle(muted)
                }
                Spacer()
                Button { move(-1) } label: { chevron("chevron.left") }.buttonStyle(.plain).accessibilityLabel("Previous day")
                DatePicker("Select a date", selection: Binding(get: { selected }, set: { selected = cal.startOfDay(for: $0); followToday = isToday }), in: ...today, displayedComponents: .date)
                    .labelsHidden().frame(width: 122).accessibilityLabel("Select a date")
                Button { move(1) } label: { chevron("chevron.right") }.buttonStyle(.plain).disabled(isToday).opacity(isToday ? 0.35 : 1).accessibilityLabel("Next day")
            }
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text("\(prayed)").font(.system(size: 29, weight: .semibold, design: .rounded))
                        Text("/ 5").font(.system(size: 15, weight: .medium)).foregroundStyle(muted)
                    }
                    Text("prayers logged as prayed").font(.system(size: 11)).foregroundStyle(muted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 9) {
                    HStack(spacing: 5) {
                        ForEach(Prayer.allCases) { p in
                            RoundedRectangle(cornerRadius: 3).fill(statusColor(store.log.status(p, on: selected))).frame(width: 28, height: 8)
                        }
                    }.accessibilityLabel("\(prayed) of 5 prayed")
                    Text(excused > 0 ? "\(excused) excused" : (prayed == 5 ? "All five logged" : "\(5 - prayed) not marked prayed"))
                        .font(.system(size: 11)).foregroundStyle(muted)
                }
            }.padding(15).background(soft.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))
            
            VStack(spacing: 0) {
                ForEach(Prayer.allCases) { prayer in
                    prayerRow(prayer)
                    if prayer != .isha { Rectangle().fill(line).frame(height: 1) }
                }
            }
            .background(Color.white.opacity(0.65), in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(line, lineWidth: 1))
            if let err = store.errorMessage {
                Text(err).font(.system(size: 12)).foregroundStyle(amber)
            } else {
                Text("Click a prayer to mark it prayed. Use the menu for other statuses.")
                    .font(.system(size: 11)).foregroundStyle(muted)
            }
        }
    }

    private func chevron(_ icon: String) -> some View {
        Image(systemName: icon).font(.system(size: 12, weight: .semibold))
            .frame(width: 28, height: 28).background(Color.white.opacity(0.7), in: RoundedRectangle(cornerRadius: 7))
            .overlay(RoundedRectangle(cornerRadius: 7).stroke(line))
    }

    private func prayerRow(_ prayer: Prayer) -> some View {
        let status = store.log.status(prayer, on: selected)
        return HStack(spacing: 10) {
            Button {
                store.set(prayer, on: selected, to: status == .prayed ? .unmarked : .prayed)
            } label: {
                HStack(spacing: 12) {
                    ZStack {
                        Circle().fill(status == .prayed ? forest : soft.opacity(0.72)).frame(width: 36, height: 36)
                        Image(systemName: status == .prayed ? "checkmark" : prayer.icon)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(status == .prayed ? .white : forest)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        Text(prayer.rawValue).font(.system(size: 15, weight: .semibold)).foregroundStyle(ink)
                        Text(prayer.timeOfDay).font(.system(size: 11)).foregroundStyle(muted)
                    }
                    Spacer()
                    Text(prayer.arabic).font(.system(size: 16)).foregroundStyle(muted)
                }.contentShape(Rectangle()).padding(.vertical, 10)
            }.buttonStyle(.plain).accessibilityLabel("\(prayer.rawValue), \(status.label)").accessibilityHint("Mark or unmark as prayed")
            Menu {
                ForEach(PrayerStatus.allCases, id: \.self) { value in
                    Button { store.set(prayer, on: selected, to: value) } label: {
                        Label(value.label, systemImage: status == value ? "checkmark" : "circle")
                    }
                }
            } label: {
                Text(status.label).font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(status == .prayed ? forest : status == .missed ? amber : muted)
                    .frame(minWidth: 65, alignment: .leading)
            }.menuStyle(.borderlessButton).fixedSize().accessibilityLabel("\(prayer.rawValue) status")
        }.padding(.horizontal, 14)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Last 7 days").font(.system(size: 22, weight: .semibold, design: .serif))
                Text("A quiet look at your consistency.").font(.system(size: 12)).foregroundStyle(muted)
            }
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(dates, id: \.self) { date in
                        dayCell(date)
                    }
                }
                Rectangle().fill(line).frame(height: 1)
                HStack {
                    Text("Prayed").font(.system(size: 12)).foregroundStyle(muted)
                    Spacer()
                    Text("\(store.log.total(.prayed, in: dates)) / 35").font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                HStack {
                    Text("Explicitly missed").font(.system(size: 12)).foregroundStyle(muted)
                    Spacer()
                    Text("\(store.log.total(.missed, in: dates))").font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                HStack {
                    Text("Excused").font(.system(size: 12)).foregroundStyle(muted)
                    Spacer()
                    Text("\(store.log.total(.excused, in: dates))").font(.system(size: 15, weight: .semibold, design: .rounded))
                }
            }.padding(13).background(Color.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 8) {
                Text("Your own pace").font(.system(size: 17, weight: .semibold, design: .serif))
                Text("This is a personal record, not a judgement. Unlogged prayers are never automatically treated as missed.")
                    .font(.system(size: 12)).foregroundStyle(muted).fixedSize(horizontal: false, vertical: true).lineSpacing(3)
            }.padding(.vertical, 6)
            Spacer(minLength: 0)
        }.frame(maxHeight: .infinity, alignment: .topLeading)
    }

    private func dayCell(_ date: Date) -> some View {
        let count = store.log.count(.prayed, on: date)
        let chosen = cal.isDate(date, inSameDayAs: selected)
        let weight: Font.Weight = chosen ? .bold : .regular
        let weekday = date.formatted(.dateTime.weekday(.abbreviated))
        let number = String(cal.component(.day, from: date))
        return Button {
            selected = date; followToday = cal.isDateInToday(date)
        } label: {
            VStack(spacing: 5) {
                Text(String(count)).font(.system(size: 11, weight: .medium, design: .monospaced)).foregroundStyle(muted)
                VStack(spacing: 4) {
                    ForEach(0..<5) { index in
                        RoundedRectangle(cornerRadius: 3).fill(index >= 5-count ? forest : soft).frame(height: 13)
                    }
                }
                Text(weekday).font(.system(size: 9, weight: weight))
                Text(number).font(.system(size: 10, weight: weight))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(chosen ? soft.opacity(0.65) : Color.clear, in: RoundedRectangle(cornerRadius: 8))
        }.buttonStyle(.plain).accessibilityLabel("\(date.formatted(date: .abbreviated, time: .omitted)), \(count) prayed")
    }

    private func statusColor(_ status: PrayerStatus) -> Color {
        switch status {
        case .prayed: return forest
        case .missed: return amber.opacity(0.7)
        case .excused: return muted.opacity(0.55)
        case .unmarked: return line
        }
    }
    private func move(_ offset: Int) {
        guard let new = cal.date(byAdding: .day, value: offset, to: selected), new <= today else { return }
        selected = new; followToday = isToday
    }
}
