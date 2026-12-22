import Foundation
import SwiftUI

enum DuaCategory: String, CaseIterable, Identifiable, Hashable, Codable, Sendable {
    case morning
    case evening
    case beforeSleep
    case afterSleep
    case goodCharacter
    case sadaqah
    case heartPurity
    case sorrowAnxiety
    case fearDistress
    case quranic
    case akhirah
    case wellbeing
    case worldlyHappiness

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morning:
            return "Morning"
        case .evening:
            return "Evening"
        case .beforeSleep:
            return "Before Sleep"
        case .afterSleep:
            return "After Sleep"
        case .goodCharacter:
            return "Good Character"
        case .sadaqah:
            return "Sadaqah"
        case .heartPurity:
            return "Heart Purity"
        case .sorrowAnxiety:
            return "Sorrow & Anxiety"
        case .fearDistress:
            return "Fear & Distress"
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
        case .morning:
            return "Remembrance at the start of the day."
        case .evening:
            return "Remembrance as evening arrives."
        case .beforeSleep:
            return "Entrusting the night to Allah."
        case .afterSleep:
            return "Gratitude on waking from sleep."
        case .goodCharacter:
            return "Kindness, humility, and upright conduct."
        case .sadaqah:
            return "Generosity and prayers for those who give."
        case .heartPurity:
            return "Softening the heart and staying sincere."
        case .sorrowAnxiety:
            return "Seeking Allah's help in hardship."
        case .fearDistress:
            return "Seeking protection in uncertainty, danger, and hardship."
        case .quranic:
            return "Supplications and recitations from the Quran."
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
        case .morning:
            return "sun.max"
        case .evening:
            return "sunset"
        case .beforeSleep:
            return "bed.double"
        case .afterSleep:
            return "sunrise"
        case .goodCharacter:
            return "person.crop.circle.badge.checkmark"
        case .sadaqah:
            return "gift"
        case .heartPurity:
            return "heart.text.square"
        case .sorrowAnxiety:
            return "cloud.rain"
        case .fearDistress:
            return "shield.lefthalf.filled"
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
        case .morning:
            return Color(red: 0.58, green: 0.37, blue: 0.10)
        case .evening:
            return Color(red: 0.56, green: 0.25, blue: 0.36)
        case .beforeSleep:
            return Color(red: 0.28, green: 0.32, blue: 0.54)
        case .afterSleep:
            return Color(red: 0.16, green: 0.43, blue: 0.48)
        case .goodCharacter:
            return Color(red: 0.20, green: 0.43, blue: 0.31)
        case .sadaqah:
            return Color(red: 0.58, green: 0.28, blue: 0.14)
        case .heartPurity:
            return Color(red: 0.66, green: 0.25, blue: 0.20)
        case .sorrowAnxiety:
            return Color(red: 0.12, green: 0.39, blue: 0.45)
        case .fearDistress:
            return Color(red: 0.57, green: 0.23, blue: 0.29)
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

    var searchKeywords: [String] {
        switch self {
        case .morning: return ["সকাল", "সকালের"]
        case .evening: return ["সন্ধ্যা", "সন্ধ্যার"]
        case .beforeSleep: return ["bedtime", "ঘুমানোর আগে", "ঘুমের আগে"]
        case .afterSleep: return ["waking", "wake up", "ঘুম থেকে ওঠা", "ঘুম থেকে উঠার"]
        case .goodCharacter: return ["akhlaq", "আখলাক", "চরিত্র", "সুন্দর আচরণ"]
        case .sadaqah: return ["sadakah", "charity", "সদকা", "সাদাকাহ", "দান"]
        case .fearDistress: return ["fear", "future", "uncertainty", "distress", "ভয়", "ভবিষ্যৎ", "দুশ্চিন্তা", "বিপদ"]
        default: return []
        }
    }
}
