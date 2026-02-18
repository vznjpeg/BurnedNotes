import Foundation
import EventKit

class NotesService {
    static let shared = NotesService()

    private let eventStore = EKEventStore()

    func requestNotesAccess(completion: @escaping (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            eventStore.requestFullAccessToReminders { granted, error in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        } else {
            eventStore.requestAccess(to: .reminder) { granted, error in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        }
    }

    func fetchNotes() -> [Note] {
        var fetchedNotes: [Note] = []

        let request = EKEventStore.fetchRequest(for: .reminder)
        request.predicate = eventStore.predicateForReminders(in: nil)

        do {
            let reminders = try eventStore.execute(request) as? [EKReminder] ?? []

            for reminder in reminders {
                let note = Note(
                    id: UUID(),
                    title: reminder.title ?? "Untitled",
                    content: reminder.notes ?? ""
                )
                fetchedNotes.append(note)
            }
        } catch {
            print("Error fetching reminders: \(error.localizedDescription)")
        }

        return fetchedNotes
    }

    func deleteReminder(_ note: Note) {
        let request = EKEventStore.fetchRequest(for: .reminder)
        request.predicate = eventStore.predicateForReminders(in: nil)

        do {
            if let reminders = try eventStore.execute(request) as? [EKReminder] {
                for reminder in reminders {
                    if reminder.title == note.title && reminder.notes == note.content {
                        try eventStore.remove(reminder, commit: true)
                        return
                    }
                }
            }
        } catch {
            print("Error deleting reminder: \(error.localizedDescription)")
        }
    }
}
