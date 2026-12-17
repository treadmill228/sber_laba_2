import Foundation

enum ProfileStorage {
    static let firstNameKey = "profile.firstName"
    static let lastNameKey = "profile.lastName"
    static let phoneKey = "profile.phone"
    static let notesKey = "profile.notes"
    static let photoKey = "profile.photo"
    static let emojiKey = "profile.emoji"

    static func clear() {
        let keys = [firstNameKey, lastNameKey, phoneKey, notesKey, photoKey, emojiKey]
        for key in keys {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}
