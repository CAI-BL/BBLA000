import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published var entries: [WorkoutEntry] = []
    @Published var bodies: [BodyRecord] = []
    @Published var settings: AppSettings = AppSettings()

    nonisolated static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        return c
    }

    init() {
        load()
        if entries.isEmpty && bodies.isEmpty {
            seedDemoData()
            save()
        }
    }

    // MARK: - 持久化

    private struct Payload: Codable {
        var entries: [WorkoutEntry]
        var bodies: [BodyRecord]
        var settings: AppSettings
    }

    private var fileURL: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("tieguan-data.json")
    }

    func save() {
        let payload = Payload(entries: entries, bodies: bodies, settings: settings)
        do {
            let data = try JSONEncoder().encode(payload)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("保存失败: \(error)")
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let payload = try? JSONDecoder().decode(Payload.self, from: data) else { return }
        entries = payload.entries
        bodies = payload.bodies
        settings = payload.settings
    }

    // MARK: - 写入

    func add(_ entry: WorkoutEntry) {
        entries.append(entry)
        entries.sort { $0.date > $1.date }
        save()
    }

    func addBody(_ record: BodyRecord) {
        bodies.append(record)
        bodies.sort { $0.date > $1.date }
        save()
    }

    func delete(_ entry: WorkoutEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func deleteBody(_ record: BodyRecord) {
        bodies.removeAll { $0.id == record.id }
        save()
    }

    func resetDemo() {
        entries.removeAll()
        bodies.removeAll()
        seedDemoData()
        save()
    }

    func clearAll() {
        entries.removeAll()
        bodies.removeAll()
        save()
    }

    // MARK: - 打卡 / 连续天数

    private var dayKeySet: Set<String> {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return Set(entries.map { fmt.string(from: $0.date) })
    }

    func hasEntry(on date: Date) -> Bool {
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        return dayKeySet.contains(fmt.string(from: date))
    }

    var streak: Int {
        let cal = AppStore.calendar
        var day = cal.startOfDay(for: Date())
        var count = 0
        // 今天没练时，仍从今天开始往前看，显示昨天的连胜
        if !hasEntry(on: day) {
            guard let y = cal.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = y
        }
        while hasEntry(on: day) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return count
    }

    var longestStreak: Int {
        let cal = AppStore.calendar
        let days = Set(entries.map { cal.startOfDay(for: $0.date) }).sorted()
        var best = 0
        var run = 0
        var last: Date?
        for d in days {
            if let l = last, let next = cal.date(byAdding: .day, value: 1, to: l), cal.isDate(next, inSameDayAs: d) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            last = d
        }
        return best
    }

    var checkedToday: Bool { hasEntry(on: Date()) }

    // MARK: - 本周

    var currentWeekDays: [Date] {
        let cal = AppStore.calendar
        let today = cal.startOfDay(for: Date())
        guard let interval = cal.dateInterval(of: .weekOfYear, for: today) else { return [] }
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: interval.start) }
    }

    var weekEntries: [WorkoutEntry] {
        let days = Set(currentWeekDays.map { AppStore.calendar.startOfDay(for: $0) })
        return entries.filter { days.contains(AppStore.calendar.startOfDay(for: $0.date)) }
    }

    var weekCheckedDays: Int {
        currentWeekDays.filter { hasEntry(on: $0) }.count
    }

    var weekCardioMinutes: Int {
        weekEntries.filter { $0.isCardio }.reduce(0) { $0 + $1.minutes }
    }

    var weekSets: Int {
        weekEntries.filter { !$0.isCardio }.reduce(0) { $0 + $1.sets }
    }

    var weekVolume: Double {
        weekEntries.filter { !$0.isCardio }.reduce(0) { $0 + $1.volume }
    }

    var todaySummary: (sets: Int, minutes: Int) {
        let cal = AppStore.calendar
        let today = entries.filter { cal.isDateInToday($0.date) }
        return (today.filter { !$0.isCardio }.reduce(0) { $0 + $1.sets },
                today.filter { $0.isCardio }.reduce(0) { $0 + $1.minutes })
    }

    // MARK: - 分组

    struct DayGroup: Identifiable {
        var id: Date
        var date: Date
        var entries: [WorkoutEntry]
        var sets: Int { entries.filter { !$0.isCardio }.reduce(0) { $0 + $1.sets } }
        var minutes: Int { entries.filter { $0.isCardio }.reduce(0) { $0 + $1.minutes } }
    }

    func grouped(filter: MuscleGroup?) -> [DayGroup] {
        let cal = AppStore.calendar
        let list = filter == nil ? entries : entries.filter { $0.muscle == filter }
        let dict = Dictionary(grouping: list) { cal.startOfDay(for: $0.date) }
        return dict.keys.sorted(by: >).map { key in
            DayGroup(id: key, date: key, entries: dict[key]!.sorted { $0.date > $1.date })
        }
    }

    // MARK: - 身体数据

    var latestBodyFat: Double? { bodies.first?.bodyFat }

    var bodyFatDelta7Days: Double? {
        guard bodies.count >= 2 else { return nil }
        let cal = AppStore.calendar
        guard let weekAgo = cal.date(byAdding: .day, value: -7, to: Date()) else { return nil }
        let recent = bodies.filter { $0.date >= weekAgo && $0.bodyFat > 0 }
        guard let first = recent.last, let last = recent.first else { return nil }
        return last.bodyFat - first.bodyFat
    }

    var bodySeries: [BodyRecord] {
        bodies.sorted { $0.date < $1.date }
    }

    // MARK: - 示例数据

    private func seedDemoData() {
        let cal = AppStore.calendar
        let today = cal.startOfDay(for: Date())

        func at(_ dayOffset: Int, hour: Int, minute: Int) -> Date {
            let d = cal.date(byAdding: .day, value: dayOffset, to: today) ?? today
            return cal.date(bySettingHour: hour, minute: minute, second: 0, of: d) ?? d
        }

        entries = [
            WorkoutEntry(date: at(0, hour: 19, minute: 10), isCardio: true, name: "跑步机爬坡",
                         muscle: .cardio, icon: "ex_treadmill",
                         incline: 12, speed: 5, minutes: 50, calories: 724, climbMeters: 500,
                         heartAvg: 123, heartMax: 145),
            WorkoutEntry(date: at(0, hour: 19, minute: 55), isCardio: false, name: "哑铃飞鸟",
                         muscle: .chest, icon: "ex_dumbbell_fly",
                         weight: 10, sets: 4, reps: 12, topWeight: 10,
                         heartAvg: 144, heartMax: 177),
            WorkoutEntry(date: at(0, hour: 20, minute: 15), isCardio: false, name: "坐姿推胸机",
                         muscle: .chest, icon: "ex_chest_press",
                         weight: 30, sets: 4, reps: 12, topWeight: 30,
                         heartAvg: 144, heartMax: 177),
            WorkoutEntry(date: at(0, hour: 20, minute: 35), isCardio: false, name: "哈克深蹲",
                         muscle: .legs, icon: "ex_hack_squat",
                         weight: 60, sets: 4, reps: 12, topWeight: 60,
                         heartAvg: 148, heartMax: 176),
            WorkoutEntry(date: at(-1, hour: 19, minute: 20), isCardio: false, name: "高位下拉",
                         muscle: .back, icon: "ex_lat_pulldown",
                         weight: 35, sets: 4, reps: 12, topWeight: 40,
                         heartAvg: 138, heartMax: 165),
            WorkoutEntry(date: at(-1, hour: 20, minute: 5), isCardio: false, name: "坐姿划船",
                         muscle: .back, icon: "ex_seated_row",
                         weight: 35, sets: 4, reps: 12, topWeight: 35,
                         heartAvg: 135, heartMax: 162),
            WorkoutEntry(date: at(-2, hour: 18, minute: 50), isCardio: true, name: "椭圆机",
                         muscle: .cardio, icon: "ex_elliptical",
                         incline: 6, speed: 8, minutes: 40, calories: 380, climbMeters: 320,
                         heartAvg: 118, heartMax: 136),
            WorkoutEntry(date: at(-2, hour: 19, minute: 40), isCardio: false, name: "腿举",
                         muscle: .legs, icon: "ex_leg_press",
                         weight: 80, sets: 4, reps: 12, topWeight: 80,
                         heartAvg: 142, heartMax: 170),
            WorkoutEntry(date: at(-3, hour: 19, minute: 30), isCardio: false, name: "哑铃侧平举",
                         muscle: .shoulder, icon: "ex_lateral_raise",
                         weight: 8, sets: 3, reps: 15, topWeight: 8,
                         heartAvg: 126, heartMax: 148)
        ]

        bodies = [
            BodyRecord(date: at(-27, hour: 8, minute: 0), weight: 72.4, bodyFat: 21.8),
            BodyRecord(date: at(-20, hour: 8, minute: 0), weight: 71.9, bodyFat: 21.5),
            BodyRecord(date: at(-13, hour: 8, minute: 0), weight: 71.5, bodyFat: 21.2),
            BodyRecord(date: at(-7, hour: 8, minute: 0), weight: 71.2, bodyFat: 21.0),
            BodyRecord(date: at(-1, hour: 8, minute: 0), weight: 70.8, bodyFat: 20.7)
        ]
    }
}
