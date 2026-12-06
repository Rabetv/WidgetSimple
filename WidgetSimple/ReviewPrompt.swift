import Foundation
import WidgetKit

/// Links to the App Store page, for the Rate and Share rows in Settings.
enum AppLinks {
    static let appStore = URL(string: "https://apps.apple.com/app/id6825777303")!
    static let writeReview = URL(string: "https://apps.apple.com/app/id6825777303?action=write-review")!
}

/// Decides when to ask for an App Store rating: once per app version, after the app was
/// opened on three different days and at least one WidgetSimple widget sits on the Home
/// Screen, so people are asked only once the widget works for them. iOS still decides
/// whether the prompt really shows (at most three times a year per person).
@MainActor
enum ReviewPrompt {
    private static let daysKey = "review.activeDays"
    private static let askedVersionKey = "review.askedVersion"

    /// Records today as a day of use, then says whether to ask now.
    static func shouldAsk() async -> Bool {
        let defaults = UserDefaults.standard
        let today = Calendar.current.startOfDay(for: .now).timeIntervalSince1970
        var days = Set(defaults.array(forKey: daysKey) as? [Double] ?? [])
        days.insert(today)
        defaults.set(Array(days.sorted().suffix(10)), forKey: daysKey)

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        guard days.count >= 3, defaults.string(forKey: askedVersionKey) != version else { return false }
        guard let widgets = try? await WidgetCenter.shared.currentConfigurations(), !widgets.isEmpty else {
            return false
        }
        defaults.set(version, forKey: askedVersionKey)
        return true
    }
}
