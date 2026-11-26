import Foundation
import SwiftUI

enum DuaCategory: String, CaseIterable, Identifiable, Hashable {
    case heartPurity
    case sorrowAnxiety
    case quranic
    case akhirah
    case wellbeing
    case worldlyHappiness

    var id: String { rawValue }

    var title: String {
        switch self {
        case .heartPurity:
            return "Heart Purity"
        case .sorrowAnxiety:
            return "Sorrow & Anxiety"
        case .quranic:
            return "Quranic Duas"
        case .akhirah:
            return "Akhirah"
        case .wellbeing:
            return "Well-Being"
        case .worldlyHappiness:
            return "Worldly Good"
        }
    }

    var subtitle: String {
        switch self {
        case .heartPurity:
            return "Softening the heart and staying sincere."
        case .sorrowAnxiety:
            return "Seeking Allah's help in hardship."
        case .quranic:
            return "Supplications taught in the Quran."
        case .akhirah:
            return "For forgiveness, mercy, and the hereafter."
        case .wellbeing:
            return "Health, peace, and protection."
        case .worldlyHappiness:
            return "Good in this world with goodness in the next."
        }
    }

    var symbol: String {
        switch self {
        case .heartPurity:
            return "heart.text.square"
        case .sorrowAnxiety:
            return "cloud.rain"
        case .quranic:
            return "book.closed"
        case .akhirah:
            return "moon.stars"
        case .wellbeing:
            return "cross.case"
        case .worldlyHappiness:
            return "sun.max"
        }
    }

    var tint: Color {
        switch self {
        case .heartPurity:
            return Color(red: 0.66, green: 0.25, blue: 0.20)
        case .sorrowAnxiety:
            return Color(red: 0.12, green: 0.39, blue: 0.45)
        case .quranic:
            return Color(red: 0.52, green: 0.35, blue: 0.12)
        case .akhirah:
            return Color(red: 0.18, green: 0.23, blue: 0.48)
        case .wellbeing:
            return Color(red: 0.18, green: 0.47, blue: 0.27)
        case .worldlyHappiness:
            return Color(red: 0.77, green: 0.49, blue: 0.14)
        }
    }
}
