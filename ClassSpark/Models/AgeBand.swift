import Foundation
import SwiftUI

enum AgeBand: String, CaseIterable, Codable, Identifiable, Hashable {
    case earlyChildhood
    case earlyElementary
    case upperElementary

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .earlyChildhood: return "Pre-K & Kindergarten"
        case .earlyElementary: return "Grades 1–2"
        case .upperElementary: return "Grades 3–5"
        }
    }

    var shortName: String {
        switch self {
        case .earlyChildhood: return "Pre-K / K"
        case .earlyElementary: return "Grades 1–2"
        case .upperElementary: return "Grades 3–5"
        }
    }

    var ageRangeLabel: String {
        switch self {
        case .earlyChildhood: return "Ages 4–6"
        case .earlyElementary: return "Ages 6–8"
        case .upperElementary: return "Ages 8–11"
        }
    }

    var subtitle: String {
        switch self {
        case .earlyChildhood: return "Playful movement, songs, colors & simple partner play"
        case .earlyElementary: return "Teamwork, phonics/word play, brain breaks & storytelling"
        case .upperElementary: return "Strategy games, STEM sprints, logic riddles & creative improv"
        }
    }

    var iconName: String {
        switch self {
        case .earlyChildhood: return "teddybear.fill"
        case .earlyElementary: return "pencil.and.outline"
        case .upperElementary: return "lightbulb.fill"
        }
    }

    var color: Color {
        switch self {
        case .earlyChildhood: return .pink
        case .earlyElementary: return .teal
        case .upperElementary: return .indigo
        }
    }

    static let defaultSelection: Set<AgeBand> = [.earlyElementary]
}
