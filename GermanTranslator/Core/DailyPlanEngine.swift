import Foundation

public struct DailyPlanEngine: Sendable {
    public static let practiceBlockCount = 4
    public static let practiceDuration: TimeInterval = 12 * 60
    public static let breakCount = 3
    public static let breakDuration: TimeInterval = 2 * 60
    public static let reviewDuration: TimeInterval = 6 * 60
    public static let defaultListeningShare = 0.6
    public static let defaultActiveShare = 0.4

    public init() {}

    public func dateKey(_ date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }

    public func makePlan(for date: Date = Date(), calendar: Calendar = .current) -> DailyPlan {
        var blocks: [PlanBlock] = []
        for index in 0..<Self.practiceBlockCount {
            blocks.append(
                PlanBlock(
                    kind: .practice,
                    duration: Self.practiceDuration,
                    listeningShare: Self.defaultListeningShare,
                    activeShare: Self.defaultActiveShare
                )
            )
            if index < Self.breakCount {
                blocks.append(PlanBlock(kind: .breakTime, duration: Self.breakDuration, listeningShare: 0, activeShare: 0))
            }
        }
        blocks.append(PlanBlock(kind: .review, duration: Self.reviewDuration, listeningShare: 0.5, activeShare: 0.5))
        return DailyPlan(dateKey: dateKey(date, calendar: calendar), blocks: blocks)
    }

    public func advance(plan: DailyPlan, seconds: TimeInterval, kind: PlanBlockKind) -> DailyPlan {
        var next = plan
        guard next.blocks.indices.contains(next.currentBlockIndex) else { return next }
        if next.blocks[next.currentBlockIndex].kind != kind {
            if let matching = next.blocks.firstIndex(where: { $0.kind == kind && !$0.isComplete }) {
                next.currentBlockIndex = matching
            }
        }
        next.blocks[next.currentBlockIndex].elapsed += max(0, seconds)
        while next.blocks.indices.contains(next.currentBlockIndex), next.blocks[next.currentBlockIndex].isComplete {
            if next.currentBlockIndex < next.blocks.count - 1 {
                next.currentBlockIndex += 1
            } else {
                break
            }
        }
        return next
    }

    public func totals(in plan: DailyPlan) -> (practice: TimeInterval, breaks: TimeInterval, review: TimeInterval) {
        let practice = plan.blocks.filter { $0.kind == .practice }.reduce(0) { $0 + $1.elapsed }
        let breaks = plan.blocks.filter { $0.kind == .breakTime }.reduce(0) { $0 + $1.elapsed }
        let review = plan.blocks.filter { $0.kind == .review }.reduce(0) { $0 + $1.elapsed }
        return (practice, breaks, review)
    }
}

public struct SessionClock: Sendable {
    public init() {}

    public func tick(
        state: SessionState,
        seconds: TimeInterval,
        scene: SessionScene,
        planKind: PlanBlockKind
    ) -> SessionState {
        var next = state
        let delta = max(0, seconds)
        switch scene {
        case .background:
            next.backgroundSeconds += delta
        case .active:
            switch planKind {
            case .practice:
                next.activePracticeSeconds += delta
                if next.practiceStep == .listen || next.practiceStep == .translation {
                    next.listeningSeconds += delta
                } else {
                    next.activeResponseSeconds += delta
                }
            case .breakTime:
                next.breakSeconds += delta
            case .review:
                next.activePracticeSeconds += delta
                next.activeResponseSeconds += delta
            }
        }
        next.lastUpdated = Date()
        return next
    }
}

public enum SessionScene: String, Sendable {
    case active
    case background
}

public struct PracticeFlow: Sendable {
    public init() {}

    public func advanceStep(_ step: PracticeStep) -> PracticeStep {
        switch step {
        case .listen: return .translation
        case .translation: return .comprehension
        case .comprehension: return .tutor
        case .tutor: return .complete
        case .complete: return .complete
        }
    }

    public func tutorTurnCount(for excerpt: Excerpt) -> Int {
        min(3, max(2, excerpt.tutorPrompts.count))
    }
}
