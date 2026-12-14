import Foundation

// MARK: - 训练部位

enum MuscleGroup: String, Codable, CaseIterable, Identifiable {
    case chest, back, legs, shoulder, arm, cardio

    var id: String { rawValue }

    var title: String {
        switch self {
        case .chest:    return "胸"
        case .back:     return "背"
        case .legs:     return "腿臀"
        case .shoulder: return "肩"
        case .arm:      return "手臂"
        case .cardio:   return "有氧"
        }
    }

    /// 全量筛选顺序
    static let filterOrder: [MuscleGroup] = [.cardio, .chest, .back, .legs, .shoulder, .arm]
}

// MARK: - 一条训练记录

struct WorkoutEntry: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date = Date()
    var isCardio: Bool = false
    var name: String = ""
    var muscle: MuscleGroup = .chest
    /// Assets 里的示意图名字
    var icon: String = "ex_chest_press"

    // 有氧
    var incline: Double = 0        // 坡度 %
    var speed: Double = 0          // 速度 km/h
    var minutes: Int = 0           // 时长
    var calories: Int = 0          // 千卡
    var climbMeters: Int = 0       // 累计爬升 m

    // 力量
    var weight: Double = 0         // 当前组重量 kg
    var sets: Int = 0              // 组数
    var reps: Int = 0              // 每组次数
    var topWeight: Double = 0      // 本动作最重

    // 心率
    var heartAvg: Int = 0
    var heartMax: Int = 0

    var note: String = ""

    var totalReps: Int { sets * reps }
    var volume: Double { topWeight > 0 ? topWeight * Double(totalReps) : weight * Double(totalReps) }
    var estOneRM: Double {
        let base = topWeight > 0 ? topWeight : weight
        return base * (1 + Double(max(reps, 1)) / 30.0)
    }

    /// 自动补全有氧派生数据
    mutating func fillCardioDerived() {
        let hours = Double(minutes) / 60.0
        climbMeters = Int((hours * speed * 1000.0 * incline / 100.0).rounded())
        calories = Int((Double(minutes) * (speed * 1.1 + incline * 0.55 + 4.2)).rounded())
    }
}

// MARK: - 身体数据

struct BodyRecord: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date = Date()
    var weight: Double = 0        // kg
    var bodyFat: Double = 0       // %
}

// MARK: - 设置

struct AppSettings: Codable, Equatable {
    var reminderEnabled: Bool = false
    var hour: Int = 19
    var minute: Int = 30
    /// Calendar 的 weekday：1 = 周日
    var weekdays: Set<Int> = [2, 3, 4, 5, 6]
    var weeklyTargetDays: Int = 4
    var weeklyTargetMinutes: Int = 150
    var petName: String = "铁馆健身"
}

// MARK: - 动作库

struct ExerciseItem: Identifiable, Hashable {
    var id: String { name }
    var name: String
    var icon: String
    var muscle: MuscleGroup
    var isCardio: Bool = false
    var tip: String
    var defaultWeight: Double = 20
    var defaultReps: Int = 12
    var defaultSets: Int = 4
}

enum ExerciseLibrary {
    static let all: [ExerciseItem] = [
        .init(name: "跑步机爬坡", icon: "ex_treadmill", muscle: .cardio, isCardio: true,
              tip: "坡度 10~15%、速度 4.5~6 km/h 快走，心率控制在最大心率的 65%~75%，膝盖压力小。"),
        .init(name: "椭圆机", icon: "ex_elliptical", muscle: .cardio, isCardio: true,
              tip: "全程脚不离踏板，阻力调到手能轻松摆动，适合练后低强度有氧收尾。"),
        .init(name: "哑铃飞鸟", icon: "ex_dumbbell_fly", muscle: .chest,
              tip: "肘微屈固定角度，下放到胸肌有拉伸感即可，别用肩关节硬顶。", defaultWeight: 10, defaultReps: 12, defaultSets: 4),
        .init(name: "史密斯卧推", icon: "ex_smith_bench", muscle: .chest,
              tip: "肩胛骨收紧下沉，杠铃触胸位置在乳头连线，肘部约 45° 夹角。", defaultWeight: 40, defaultReps: 10, defaultSets: 4),
        .init(name: "坐姿推胸机", icon: "ex_chest_press", muscle: .chest,
              tip: "把手高度对齐胸部中线，推出时呼气、回程 3 秒慢放。", defaultWeight: 30, defaultReps: 12, defaultSets: 4),
        .init(name: "蝴蝶机夹胸", icon: "ex_pec_deck", muscle: .chest,
              tip: "胸椎微挺，用胸肌把两侧挡臂夹合，不要靠手臂甩。", defaultWeight: 25, defaultReps: 12, defaultSets: 3),
        .init(name: "高位下拉", icon: "ex_lat_pulldown", muscle: .back,
              tip: "先沉肩再拉，杆子拉到锁骨下方，想象用肘往腰后按。", defaultWeight: 35, defaultReps: 12, defaultSets: 4),
        .init(name: "坐姿划船", icon: "ex_seated_row", muscle: .back,
              tip: "躯干保持垂直微前倾，拉到腹部时夹紧肩胛，别靠身体后仰借力。", defaultWeight: 35, defaultReps: 12, defaultSets: 4),
        .init(name: "哈克深蹲", icon: "ex_hack_squat", muscle: .legs,
              tip: "双脚与肩同宽踩实踏板，下蹲到大腿接近 90°，膝盖跟随脚尖方向。", defaultWeight: 60, defaultReps: 12, defaultSets: 4),
        .init(name: "腿举", icon: "ex_leg_press", muscle: .legs,
              tip: "腰背贴紧靠垫，下放到膝角约 90° 就推起，避免腰椎离开垫面。", defaultWeight: 80, defaultReps: 12, defaultSets: 4),
        .init(name: "坐姿腿屈伸", icon: "ex_leg_extension", muscle: .legs,
              tip: "顶端停顿 1 秒挤压股四头肌，回程慢放，重量别贪大。", defaultWeight: 30, defaultReps: 12, defaultSets: 3),
        .init(name: "哑铃侧平举", icon: "ex_lateral_raise", muscle: .shoulder,
              tip: "手肘微屈带动，抬到与肩同高即可，全程不要耸肩。", defaultWeight: 8, defaultReps: 15, defaultSets: 3)
    ]

    static func items(for muscle: MuscleGroup) -> [ExerciseItem] {
        all.filter { $0.muscle == muscle }
    }

    static func strengthItems() -> [ExerciseItem] {
        all.filter { !$0.isCardio }
    }
}
