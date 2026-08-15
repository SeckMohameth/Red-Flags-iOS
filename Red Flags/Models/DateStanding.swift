import Foundation

enum ScoreBand: String {
    case positive
    case neutral
    case negative

    init(score: Int) {
        if score > 0 {
            self = .positive
        } else if score < 0 {
            self = .negative
        } else {
            self = .neutral
        }
    }

    var accessibilityDescription: String {
        switch self {
        case .positive: "ahead"
        case .neutral: "even"
        case .negative: "behind"
        }
    }
}

struct DateStanding: Identifiable {
    let person: Person
    let greenCount: Int
    let redCount: Int
    let netScore: Int
    let rank: Int

    var id: UUID { person.id }
    var scoreBand: ScoreBand { ScoreBand(score: netScore) }

    static func ranked(from people: [Person]) -> [DateStanding] {
        let unranked = people.map { person in
            let flags = person.flags ?? []
            let greenCount = flags.count(where: \.isGreenFlag)
            let redCount = flags.count - greenCount
            return (person: person, greenCount: greenCount, redCount: redCount)
        }
        .sorted { lhs, rhs in
            let lhsScore = lhs.greenCount - lhs.redCount
            let rhsScore = rhs.greenCount - rhs.redCount
            if lhsScore != rhsScore { return lhsScore > rhsScore }
            if lhs.greenCount != rhs.greenCount { return lhs.greenCount > rhs.greenCount }
            return lhs.person.name.localizedCaseInsensitiveCompare(rhs.person.name) == .orderedAscending
        }

        return unranked.enumerated().map { index, value in
            DateStanding(
                person: value.person,
                greenCount: value.greenCount,
                redCount: value.redCount,
                netScore: value.greenCount - value.redCount,
                rank: index + 1
            )
        }
    }
}
