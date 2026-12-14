import SwiftUI
import Charts

struct RecordsView: View {
    @EnvironmentObject private var store: AppStore

    @State private var filter: MuscleGroup? = nil
    @State private var mode: Int = 0
    @State private var showCardio = false
    @State private var showStrength = false
    @State private var selected: WorkoutEntry?
    @State private var showLibrary = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    segmented
                    actionCards
                    summaryCard
                    if mode == 0 {
                        filterBar
                        logList
                    } else {
                        StatsPanel()
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }
            .sheet(isPresented: $showCardio) { AddCardioSheet() }
            .sheet(isPresented: $showStrength) { AddStrengthSheet() }
            .sheet(item: $selected) { entry in
                EntryDetailSheet(entry: entry)
                    .presentationDetents([.medium, .large])
            }
            .navigationDestination(isPresented: $showLibrary) { ExerciseLibraryView() }
        }
    }

    // MARK: 顶部

    private var header: some View {
        HStack {
            RoundIconButton(systemName: "chart.bar.xaxis") { mode = 1 }
            Spacer()
            Text("训练记录")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Theme.text)
            Spacer()
            HStack(spacing: 10) {
                Button { showLibrary = true } label: {
                    Image(systemName: "square.grid.2x2")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.green)
                }
                Button { showStrength = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(Color(hex: "06301E"))
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(Theme.green))
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Capsule().fill(Color.white.opacity(0.06)))
            .overlay(Capsule().stroke(Theme.green.opacity(0.3), lineWidth: 1))
        }
        .padding(.top, 8)
    }

    private var segmented: some View {
        HStack(spacing: 0) {
            segmentButton("训练日志", index: 0)
            segmentButton("统计分析", index: 1)
        }
        .padding(4)
        .background(Capsule().fill(Color.white.opacity(0.05)))
    }

    private func segmentButton(_ title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.18)) { mode = index }
        } label: {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(mode == index ? Theme.text : Theme.sub)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    Capsule().fill(mode == index ? Color.white.opacity(0.12) : Color.clear)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: 两个录入入口

    private var actionCards: some View {
        HStack(spacing: 12) {
            actionCard(title: "记有氧爬坡", subtitle: "坡度 · 速度 · 时长",
                       icon: "figure.walk", gradient: Theme.cardio) { showCardio = true }
            actionCard(title: "记力量器械", subtitle: "看图选器械 · 重量组数",
                       icon: "dumbbell.fill", gradient: Theme.strength) { showStrength = true }
        }
    }

    private func actionCard(title: String, subtitle: String, icon: String,
                            gradient: LinearGradient, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .regular))
                        .foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                }
                .padding(.bottom, 26)

                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.top, 4)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous).fill(gradient)
            )
            .shadow(color: Color.black.opacity(0.25), radius: 10, y: 6)
        }
        .buttonStyle(.plain)
    }

    // MARK: 本周统计条

    private var summaryCard: some View {
        HStack(spacing: 18) {
            statBlock(title: "本周记录", value: "\(store.weekEntries.count)", unit: "项", color: Theme.green)
            statBlock(title: "有氧时长", value: "\(store.weekCardioMinutes)", unit: "分", color: Theme.orange)
            statBlock(title: "力量组数", value: "\(store.weekSets)", unit: "组", color: Theme.blue)
            Spacer(minLength: 0)
            Button { mode = 1 } label: {
                VStack(spacing: 4) {
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 15, weight: .semibold))
                    Text("看统计").font(.system(size: 10.5, weight: .medium))
                }
                .foregroundStyle(Theme.green)
                .frame(width: 62, height: 56)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.green.opacity(0.12)))
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .glassCard()
    }

    private func statBlock(title: String, value: String, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(Theme.subDim)
            HStack(spacing: 2) {
                Text(value).font(.system(size: 18, weight: .bold)).foregroundStyle(color)
                Text(unit).font(.system(size: 10)).foregroundStyle(Theme.subDim)
            }
        }
    }

    // MARK: 筛选

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "全部", active: filter == nil) { filter = nil }
                chip(title: "有氧", active: filter == .cardio) { filter = .cardio }
                ForEach(MuscleGroup.filterOrder.filter { $0 != .cardio }) { m in
                    chip(title: m.title, active: filter == m) { filter = m }
                }
            }
            .padding(.vertical, 2)
        }
    }

    private func chip(title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(active ? Color(hex: "06301E") : Theme.text.opacity(0.9))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(active ? AnyShapeStyle(Theme.hero) : AnyShapeStyle(Color.white.opacity(0.07)))
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: 列表

    private var logList: some View {
        VStack(spacing: 14) {
            if store.grouped(filter: filter).isEmpty {
                EmptyHint(text: "这里还没有训练记录，点上面的大卡片记一笔", systemName: "list.bullet.rectangle")
                    .glassCard()
            } else {
                ForEach(store.grouped(filter: filter)) { group in
                    dayCard(group)
                }
            }
        }
    }

    private func dayCard(_ group: AppStore.DayGroup) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Text(Fmt.day(group.date))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Text(Fmt.weekday(group.date))
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.sub)
                }
                Spacer()
                HStack(spacing: 6) {
                    if group.sets > 0 {
                        Text("力量 \(group.sets) 组")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.sub)
                    }
                    if group.minutes > 0 {
                        Text("· 有氧 \(group.minutes) 分")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Theme.sub)
                    }
                }
            }

            ForEach(group.entries.indices, id: \.self) { index in
                let entry = group.entries[index]
                if index > 0 {
                    Divider().overlay(Theme.divider)
                }
                Button {
                    selected = entry
                } label: {
                    EntryRow(entry: entry)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .glassCard()
    }
}

// MARK: - 单条记录

struct EntryRow: View {
    var entry: WorkoutEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ExerciseThumb(icon: entry.icon, size: 56)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text(entry.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    TagChip(text: entry.muscle.title, color: entry.muscle.color)
                    Spacer(minLength: 0)
                    HStack(spacing: 3) {
                        Image(systemName: "hand.thumbsup.fill").font(.system(size: 9))
                        Text("刚好合适").font(.system(size: 10.5, weight: .medium))
                    }
                    .foregroundStyle(Theme.gold)
                }

                if entry.isCardio {
                    Text("坡度 \(Int(entry.incline))% · 速度 \(Fmt.oneDecimal(entry.speed)) km/h · \(entry.minutes) 分钟")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.sub)
                    HStack(spacing: 10) {
                        Text("约爬升 \(entry.climbMeters)m")
                            .foregroundStyle(Theme.gold)
                        Text("约 \(entry.calories) 千卡")
                            .foregroundStyle(Theme.orange)
                        heart
                    }
                    .font(.system(size: 11.5))
                } else {
                    Text("\(Fmt.oneDecimal(entry.weight)) kg × \(entry.reps) 次 × \(entry.sets) 组")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Theme.sub)
                    HStack(spacing: 10) {
                        Text("总容量 \(Fmt.volume(entry.volume))")
                            .foregroundStyle(Theme.green)
                        Text("估算 1RM \(Int(entry.estOneRM.rounded()))kg")
                            .foregroundStyle(Theme.subDim)
                        heart
                    }
                    .font(.system(size: 11.5))
                }
            }
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }

    private var heart: some View {
        HStack(spacing: 3) {
            Image(systemName: "heart.fill")
                .font(.system(size: 9))
                .foregroundStyle(Theme.pink)
            Text("均\(entry.heartAvg)/峰\(entry.heartMax)")
                .foregroundStyle(Theme.pink.opacity(0.9))
        }
    }
}

// MARK: - 记录详情

struct EntryDetailSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    var entry: WorkoutEntry

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 14) {
                    ExerciseThumb(icon: entry.icon, size: 72, radius: 20)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(entry.name)
                            .font(.system(size: 20, weight: .bold))
                        HStack(spacing: 6) {
                            TagChip(text: entry.muscle.title, color: entry.muscle.color)
                            Text("\(Fmt.day(entry.date)) \(Fmt.time(entry.date))")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.sub)
                        }
                    }
                    Spacer()
                }

                if entry.isCardio {
                    detailGrid([
                        ("坡度", "\(Int(entry.incline))%"),
                        ("速度", "\(Fmt.oneDecimal(entry.speed)) km/h"),
                        ("时长", "\(entry.minutes) 分钟"),
                        ("累计爬升", "\(entry.climbMeters) m"),
                        ("消耗", "\(entry.calories) 千卡"),
                        ("心率", "均\(entry.heartAvg) / 峰\(entry.heartMax)")
                    ])
                } else {
                    detailGrid([
                        ("重量", "\(Fmt.oneDecimal(entry.weight)) kg"),
                        ("组数", "\(entry.sets) 组"),
                        ("每组次数", "\(entry.reps) 次"),
                        ("总次数", "\(entry.totalReps) 次"),
                        ("总容量", Fmt.volume(entry.volume)),
                        ("估算 1RM", "\(Int(entry.estOneRM.rounded())) kg")
                    ])
                }

                if !entry.note.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("备注").font(.system(size: 13, weight: .semibold)).foregroundStyle(Theme.sub)
                        Text(entry.note).font(.system(size: 14)).foregroundStyle(Theme.text)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .glassCard(radius: 18)
                }

                Button(role: .destructive) {
                    store.delete(entry)
                    dismiss()
                } label: {
                    Text("删除这条记录")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.red.opacity(0.16)))
                        .foregroundStyle(Color.red.opacity(0.9))
                }
                .buttonStyle(.plain)
            }
            .padding(18)
        }
        .background(AppBackground())
    }

    private func detailGrid(_ items: [(String, String)]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            ForEach(items.indices, id: \.self) { index in
                let item = items[index]
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.0).font(.system(size: 11.5)).foregroundStyle(Theme.subDim)
                    Text(item.1).font(.system(size: 15, weight: .semibold)).foregroundStyle(Theme.text)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .glassCard(radius: 16, fill: Color.white.opacity(0.045))
            }
        }
    }
}

// MARK: - 统计分析

struct StatsPanel: View {
    @EnvironmentObject private var store: AppStore

    struct Point: Identifiable {
        var id = UUID()
        var label: String
        var value: Double
    }

    private var points: [Point] {
        store.currentWeekDays.map { day in
            let entries = store.entries.filter { AppStore.calendar.isDate($0.date, inSameDayAs: day) }
            let minutes = entries.filter { $0.isCardio }.reduce(0) { $0 + $1.minutes }
            let sets = entries.filter { !$0.isCardio }.reduce(0) { $0 + $1.sets }
            return Point(label: Fmt.weekday(day).replacingOccurrences(of: "周", with: ""),
                         value: Double(minutes + sets * 5))
        }
    }

    var body: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("本周训练负荷")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Spacer()
                    Text("有氧分钟 + 力量组×5")
                        .font(.system(size: 10.5))
                        .foregroundStyle(Theme.subDim)
                }

                Chart(points) { p in
                    BarMark(
                        x: .value("星期", p.label),
                        y: .value("负荷", p.value)
                    )
                    .foregroundStyle(LinearGradient(colors: [Theme.green, Theme.teal.opacity(0.5)],
                                                    startPoint: .top, endPoint: .bottom))
                    .cornerRadius(6)
                }
                .frame(height: 180)
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.07))
                        AxisValueLabel().foregroundStyle(Theme.subDim)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel().foregroundStyle(Theme.subDim)
                    }
                }
            }
            .padding(16)
            .glassCard()

            HStack(spacing: 12) {
                bigStat(title: "本周容量", value: Fmt.volume(store.weekVolume), color: Theme.green)
                bigStat(title: "打卡天数", value: "\(store.weekCheckedDays) / \(store.settings.weeklyTargetDays)", color: Theme.blue)
            }

            HStack(spacing: 12) {
                bigStat(title: "有氧时长", value: "\(store.weekCardioMinutes) 分", color: Theme.orange)
                bigStat(title: "力量组数", value: "\(store.weekSets) 组", color: Theme.purple)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("动作占比")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.text)
                ForEach(MuscleGroup.filterOrder) { m in
                    let count = store.weekEntries.filter { $0.muscle == m }.count
                    if count > 0 {
                        HStack(spacing: 10) {
                            Text(m.title)
                                .font(.system(size: 13))
                                .foregroundStyle(Theme.sub)
                                .frame(width: 42, alignment: .leading)
                            GeometryReader { geo in
                                let total = max(store.weekEntries.count, 1)
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.white.opacity(0.06))
                                    Capsule().fill(m.color.opacity(0.85))
                                        .frame(width: geo.size.width * CGFloat(count) / CGFloat(total))
                                }
                            }
                            .frame(height: 8)
                            Text("\(count)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Theme.subDim)
                                .frame(width: 20, alignment: .trailing)
                        }
                    }
                }
            }
            .padding(16)
            .glassCard()
        }
    }

    private func bigStat(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.system(size: 12)).foregroundStyle(Theme.subDim)
            Text(value).font(.system(size: 20, weight: .bold)).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .glassCard(radius: 20)
    }
}
