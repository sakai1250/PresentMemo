import Foundation
import UserNotifications

struct ReminderRule: Identifiable, Codable, Equatable {
    let id: UUID
    var weekday: Int   // 1 = Sunday ... 7 = Saturday
    var hour: Int
    var minute: Int
    var comment: String

    init(id: UUID = UUID(), weekday: Int, hour: Int, minute: Int, comment: String = "") {
        self.id = id
        self.weekday = weekday
        self.hour = hour
        self.minute = minute
        self.comment = comment
    }
}

class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let rulesKey = "pm.reminder.rules.v1"
    private let requestPrefix = "pm.reminder.rule."
    private let scheduledOccurrencesPerRule = 8

    func requestPermission() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    func loadRules() -> [ReminderRule] {
        guard let data = UserDefaults.standard.data(forKey: rulesKey),
              let decoded = try? JSONDecoder().decode([ReminderRule].self, from: data) else {
            return defaultRules()
        }
        if decoded.isEmpty {
            return defaultRules()
        }
        return decoded
    }

    func saveRules(_ rules: [ReminderRule], decks: [Deck]) {
        if let data = try? JSONEncoder().encode(rules) {
            UserDefaults.standard.set(data, forKey: rulesKey)
        }
        scheduleAll(for: decks, rules: rules)
    }

    func scheduleAll(for decks: [Deck]) {
        let rules = loadRules()
        scheduleAll(for: decks, rules: rules)
    }

    func schedule(for deck: Deck) {
        // Compatibility entrypoint
        scheduleAll(for: [deck])
    }

    func cancel(for id: UUID) {
        let center = UNUserNotificationCenter.current()
        let prefix = requestPrefix + id.uuidString
        center.getPendingNotificationRequests { requests in
            let ids = requests
                .map(\.identifier)
                .filter { $0.hasPrefix(prefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    private func scheduleAll(for decks: [Deck], rules: [ReminderRule]) {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { [requestPrefix] requests in
            let ids = requests
                .map(\.identifier)
                .filter { $0.hasPrefix(requestPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)

            guard !rules.isEmpty else { return }

            for rule in rules {
                let cards = self.notificationCards(from: decks)
                for occurrence in 0..<self.scheduledOccurrencesPerRule {
                    let content = self.makeContent(cards: cards, rule: rule, occurrence: occurrence)
                    let trigger = self.makeTrigger(for: rule, weekOffset: occurrence)
                    let request = UNNotificationRequest(
                        identifier: "\(self.requestPrefix)\(rule.id.uuidString).\(occurrence)",
                        content: content,
                        trigger: trigger
                    )
                    center.add(request, withCompletionHandler: nil)
                }
            }
        }
    }

    private func makeContent(
        cards: [(deckName: String, card: Flashcard)],
        rule: ReminderRule,
        occurrence: Int
    ) -> UNMutableNotificationContent {
        let content = UNMutableNotificationContent()
        let subtitleComment = rule.comment.trimmingCharacters(in: .whitespacesAndNewlines)

        if let target = cardForNotification(from: cards, occurrence: occurrence) {
            content.title = target.card.term
            content.body = String(
                format: NSLocalizedString("notification.word_body", comment: ""),
                target.card.definition.isEmpty ? NSLocalizedString("notification.recall_prompt", comment: "") : target.card.definition,
                target.deckName
            )
            if !subtitleComment.isEmpty {
                content.subtitle = subtitleComment
            } else {
                content.subtitle = target.deckName
            }
        } else {
            content.title = NSLocalizedString("notification.title", comment: "")
            content.body = NSLocalizedString("notification.fallback_body", comment: "")
            if !subtitleComment.isEmpty {
                content.subtitle = subtitleComment
            }
        }

        content.sound = .default
        return content
    }

    private func notificationCards(from decks: [Deck]) -> [(deckName: String, card: Flashcard)] {
        decks
            .flatMap { deck in
                deck.cards.map { (deckName: deck.name, card: $0) }
            }
            .filter { !$0.card.term.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private func cardForNotification(
        from cards: [(deckName: String, card: Flashcard)],
        occurrence: Int
    ) -> (deckName: String, card: Flashcard)? {
        guard !cards.isEmpty else { return nil }
        let sorted = cards.sorted {
            if $0.card.mastery != $1.card.mastery {
                return $0.card.mastery < $1.card.mastery
            }
            return $0.card.term.localizedStandardCompare($1.card.term) == .orderedAscending
        }
        return sorted[occurrence % sorted.count]
    }

    private func makeTrigger(for rule: ReminderRule, weekOffset: Int) -> UNCalendarNotificationTrigger {
        let calendar = Calendar.current
        var components = DateComponents()
        components.weekday = min(max(rule.weekday, 1), 7)
        components.hour = min(max(rule.hour, 0), 23)
        components.minute = min(max(rule.minute, 0), 59)

        let now = Date()
        let firstDate = calendar.nextDate(
            after: now,
            matching: components,
            matchingPolicy: .nextTime,
            direction: .forward
        ) ?? now.addingTimeInterval(60 * 60)
        let targetDate = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: firstDate) ?? firstDate
        let triggerComponents = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: targetDate)
        return UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: false)
    }

    private func defaultRules() -> [ReminderRule] {
        [ReminderRule(weekday: 2, hour: 21, minute: 0, comment: "")]
    }
}
