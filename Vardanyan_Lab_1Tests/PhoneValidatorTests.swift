import XCTest
@testable import Vardanyan_Lab_1

final class PhoneValidatorTests: XCTestCase {
    func testInternationalRussianNumber() {
        XCTAssertTrue(PhoneValidator.isValid("+79991234567"))
    }

    func testDomesticRussianNumber() {
        XCTAssertTrue(PhoneValidator.isValid("89991234567"))
        XCTAssertTrue(PhoneValidator.isValid("79991234567"))
    }

    func testFormattedNumber() {
        XCTAssertTrue(PhoneValidator.isValid("+7 (999) 123-45-67"))
        XCTAssertTrue(PhoneValidator.isValid("8 999 123 45 67"))
        XCTAssertTrue(PhoneValidator.isValid("+7-999-123-45-67"))
    }

    func testRussianLandlineAndServiceNumbers() {
        XCTAssertTrue(PhoneValidator.isValid("+7 (495) 123-45-67"))
        XCTAssertTrue(PhoneValidator.isValid("+73831234567"))
        XCTAssertTrue(PhoneValidator.isValid("88001234567"))
    }

    func testForeignNumber() {
        XCTAssertFalse(PhoneValidator.isValid("+12025550123"))
        XCTAssertFalse(PhoneValidator.isValid("+77011234567"))
        XCTAssertFalse(PhoneValidator.isValid("+76001234567"))
    }

    func testWrongLength() {
        XCTAssertFalse(PhoneValidator.isValid("+7999123456"))
        XCTAssertFalse(PhoneValidator.isValid("+799912345678"))
        XCTAssertFalse(PhoneValidator.isValid("9991234567"))
    }

    func testInvalidCharactersAndFormatting() {
        XCTAssertFalse(PhoneValidator.isValid("+7999abc4567"))
        XCTAssertFalse(PhoneValidator.isValid("+7 (999 123-45-67"))
        XCTAssertFalse(PhoneValidator.isValid("+7999.123.45.67"))
        XCTAssertFalse(PhoneValidator.isValid("+79991234567\n"))
    }

    func testEmptyNumber() {
        XCTAssertFalse(PhoneValidator.isValid(""))
        XCTAssertFalse(PhoneValidator.isValid("   "))
    }
}
