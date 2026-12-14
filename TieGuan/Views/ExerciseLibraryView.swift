import SwiftUI

struct ExerciseLibraryView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss

    @State private var filter: MuscleGroup? = nil
    @State private var detail: ExerciseItem?
    @State private var quickAdd: ExerciseItem?

    private var items: [ExerciseItem] {
        guard let f = filter else { return ExerciseLibrary.all }
        return ExerciseLibrary.items(for: f)
    }

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                chips
                Text("点开看动作要点，长按直接记一组")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.subDim)

                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(items) { item in
                        card(item)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .background(AppBackground())
        .navigationTitle("器械图鉴")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $detail) { item in
            ExerciseDetailSheet(item: item)
                .presentationDetents([.medium])
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip("全部", active: filter == nil) { filter = nil }
                ForEach(MuscleGroup.filterOrder) { m in
                    chip(m.title, active: filter == m) { filter = m }
                }
            }
        }
    }

    private func chip(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(active ? Color(hex: "06301E") : Theme.text.opacity(0.9))
                .padding(.horizontal, 15)
                .padding(.vertical, 7)
                .background(Capsule().fill(active ? AnyShapeStyle(Theme.hero) : AnyShapeStyle(Color.white.opacity(0.07))))
        }
        .buttonStyle(.plain)
    }

    private func card(_ item: ExerciseItem) -> some View {
        Button {
            detail = item
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                ExerciseThumb(icon: item.icon, size: 150, radius: 18)
                    .frame(maxWidth: .infinity)
                    .frame(height: 110)
                    .clipped()
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.text)
                    Spacer(minLength: 0)
                    TagChip(text: item.muscle.title, color: item.muscle.color)
                }
                Text(item.tip)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.subDim)
                    .lineLimit(1)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(radius: 20)
        }
        .buttonStyle(.plain)
    }
}

struct ExerciseDetailSheet: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.dismiss) private var dismiss
    var item: ExerciseItem

    @State private var weight: Double = 20
    @State private var sets: Int = 4
    @State private var reps: Int = 12

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    ExerciseThumb(icon: item.icon, size: 96, radius: 22)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(item.name).font(.system(size: 19, weight: .bold)).foregroundStyle(Theme.text)
                        TagChip(text: item.muscle.title, color: item.muscle.color)
                        Text(item.tip)
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.sub)
                            .lineSpacing(2)
                    }
                }

                Divider().overlay(Theme.divider)

                VStack(spacing: 12) {
                    HStack {
                        Text("重量").font(.system(size: 12.5)).foregroundStyle(Theme.sub)
                        Spacer()
                        Text("\(Fmt.oneDecimal(weight)) kg")
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundStyle(Theme.green)
                    }
                    Slider(value: $weight, in: 2...200, step: 2).tint(Theme.green)
                    HStack(spacing: 14) {
                        countBox(title: "组数", value: sets) { sets = max(1, sets - 1) } plus: { sets += 1 }
                        countBox(title: "次数", value: reps) { reps = max(1, reps - 1) } plus: { reps += 1 }
                    }
                }

                Button {
                    store.add(WorkoutEntry(isCardio: false, name: item.name, muscle: item.muscle,
                                           icon: item.icon, weight: weight, sets: sets, reps: reps,
                                           topWeight: weight, heartAvg: 140, heartMax: 172))
                    dismiss()
                } label: {
                    Text("记一组，保存")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color(hex: "06301E"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.hero))
                }
                .buttonStyle(.plain)
            }
            .padding(18)
        }
        .background(AppBackground())
        .onAppear {
            weight = item.defaultWeight
            reps = item.defaultReps
            sets = item.defaultSets
        }
    }

    private func countBox(title: String, value: Int,
                          minus: @escaping () -> Void, plus: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            Button(action: minus) {
                Image(systemName: "minus").font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Theme.green)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color.white.opacity(0.07)))
            }
            .buttonStyle(.plain)
            VStack(spacing: 0) {
                Text("\(value)").font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.text)
                Text(title).font(.system(size: 9)).foregroundStyle(Theme.subDim)
            }
            .frame(minWidth: 32)
            Button(action: plus) {
                Image(systemName: "plus").font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Theme.green)
                    .frame(width: 24, height: 24)
                    .background(Circle().fill(Color.white.opacity(0.07)))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.03)))
    }
}
