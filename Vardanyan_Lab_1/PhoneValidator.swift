import Foundation

enum PhoneValidator {
    nonisolated static func isValid(_ phone: String) -> Bool {
        let pattern = #"\A(?:\+7|8|7)[ -]?(?:\([3489][0-9]{2}\)|[3489][0-9]{2})[ -]?[0-9]{3}[ -]?[0-9]{2}[ -]?[0-9]{2}\z"#
        return phone.range(of: pattern, options: .regularExpression) != nil
    }
}
