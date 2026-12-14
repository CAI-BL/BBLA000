import SwiftUI
import Charts

struct BodyView: View {
    @EnvironmentObject private var store: AppStore
    @State private var showAdd = false

    private var series: [BodyRecord] { store.bodySeries }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    header
                    summary
                    weightChart
                    fatChart
                    historyList
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }
            .sheet(isPresented: $showAdd) { AddBodySheet() }
        }
    }

    private var header: some View {
        HStack {
            Text("身体变化")
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(Theme.text)
            Spacer()
            Button { showAdd = true } label: {
                HStack(spacing: 5) {
                    Image(systemName: "plus").font(.system(size: 11, weight: .bold))
                    Text("记一笔").font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(Color(hex: "06301E"))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(Capsule().fill(Theme.hero))
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }

    private var summary: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("最新体重").font(.system(size: 12)).foregroundStyle(Theme.subDim)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(series.last.map { Fmt.oneDecimal($0.weight) } ?? "--")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Text("kg").font(.system(size: 12)).foregroundStyle(Theme.subDim)
                }
                if let first = series.first, let last = series.last, series.count > 1 {
                    Text(Fmt.delta(last.weight - first.weight, unit: " kg"))
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundStyle(last.weight <= first.weight ? Theme.green : Theme.orange)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .glassCard(radius: 20)

            VStack(alignment: .leading, spacing: 6) {
                Text("最新体脂").font(.system(size: 12)).foregroundStyle(Theme.subDim)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(series.last.map { Fmt.oneDecimal($0.bodyFat) } ?? "--")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Theme.text)
                    Text("%").font(.system(size: 12)).foregroundStyle(Theme.subDim)
                }
                Text(store.bodyFatDelta7Days.map { Fmt.delta($0, unit: "%") + "（7日）" } ?? "暂无对比")
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Theme.blue)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .glassCard(radius: 20)
        }
    }

    private var weightChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("体重趋势")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.text)
            if series.count < 2 {
                EmptyHint(text: "记两条以上就能看到趋势", systemName: "chart.line.uptrend.xyaxis")
            } else {
                Chart(series) { item in
                    AreaMark(x: .value("日期", item.date), y: .value("体重", item.weight))
                        .foregroundStyle(LinearGradient(colors: [Theme.green.opacity(0.35), .clear],
                                                        startPoint: .top, endPoint: .bottom))
                    LineMark(x: .value("日期", item.date), y: .value("体重", item.weight))
                        .foregroundStyle(Theme.green)
                        .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round))
                    PointMark(x: .value("日期", item.date), y: .value("体重", item.weight))
                        .foregroundStyle(Theme.green)
                }
                .frame(height: 170)
                .chartYScale(domain: yDomain(\.weight))
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisValueLabel(format: .dateTime.month().day())
                            .foregroundStyle(Theme.subDim)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                        AxisValueLabel().foregroundStyle(Theme.subDim)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private var fatChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("体脂率趋势")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.text)
            if series.count < 2 {
                EmptyHint(text: "记两条以上就能看到趋势", systemName: "chart.bar.xaxis")
            } else {
                Chart(series) { item in
                    LineMark(x: .value("日期", item.date), y: .value("体脂", item.bodyFat))
                        .foregroundStyle(Theme.blue)
                        .lineStyle(StrokeStyle(lineWidth: 2.4, lineCap: .round))
                    PointMark(x: .value("日期", item.date), y: .value("体脂", item.bodyFat))
                        .foregroundStyle(Theme.blue)
                }
                .frame(height: 150)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                        AxisValueLabel(format: .dateTime.month().day())
                            .foregroundStyle(Theme.subDim)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine().foregroundStyle(Color.white.opacity(0.06))
                        AxisValueLabel().foregroundStyle(Theme.subDim)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }

    private var historyList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("历史记录")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.text)
            if series.isEmpty {
                EmptyHint(text: "还没有身体数据", systemName: "scalemass")
            } else {
                ForEach(series.reversed()) { item in
                    HStack {
                        Text("\(Fmt.day(item.date)) \(Fmt.time(item.date))")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.sub)
                        Spacer()
                        Text("\(Fmt.oneDecimal(item.weight)) kg")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(Theme.text)
                        Text("\(Fmt.oneDecimal(item.bodyFat))%")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(Theme.blue)
                            .frame(width: 58, alignment: .trailing)
                    }
                    .padding(.vertical, 7)
                    Divider().overlay(Theme.divider)
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    private func yDomain(_ keyPath: KeyPath<BodyRecord, Double>) -> ClosedRange<Double> {
        let values = series.map { $0[keyPath: keyPath] }
        guard let minValue = values.min(), let maxValue = values.max() else { return 60...80 }
        return (minValue - 2)...(maxValue + 2)
    }
}

// MARK: - 记录身体数据

struct AddBodySheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var weight: Double = 71
    @State private var bodyFat: Double = 21
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()
                VStack(spacing: 18) {
                    VStack(spacing: 10) {
                        HStack {
                            Text("体重").foregroundStyle(Theme.sub)
                            Spacer()
                            Text("\(Fmt.oneDecimal(weight)) kg")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.green)
                        }
                        Slider(value: $weight, in: 35...150, step: 0.1).tint(Theme.green)
                    }
                    .padding(16)
                    .glassCard()

                    VStack(spacing: 10) {
                        HStack {
                            Text("体脂率").foregroundStyle(Theme.sub)
                            Spacer()
                            Text("\(Fmt.oneDecimal(bodyFat)) %")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.blue)
                        }
                        Slider(value: $bodyFat, in: 5...45, step: 0.1).tint(Theme.blue)
                    }
                    .padding(16)
                    .glassCard()

                    DatePicker("日期", selection: $date, displayedComponents: [.date, .hourAndMinute])
                        .font(.system(size: 13))
                        .padding(16)
                        .glassCard()

                    Button {
                        store.addBody(BodyRecord(date: date, weight: weight, bodyFat: bodyFat))
                        dismiss()
                    } label: {
                        Text("保存")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color(hex: "06301E"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.hero))
                    }
                    .buttonStyle(.plain)

                    Spacer()
                }
                .padding(16)
            }
            .navigationTitle("记身体数据")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }.foregroundStyle(Theme.sub)
                }
            }
            .onAppear {
                weight = store.bodies.first?.weight ?? 71
                bodyFat = store.bodies.first?.bodyFat ?? 21
            }
        }
    }
}
