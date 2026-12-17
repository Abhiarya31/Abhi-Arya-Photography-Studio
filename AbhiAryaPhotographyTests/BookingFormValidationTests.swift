import XCTest
@testable import AbhiAryaPhotography

final class BookingFormValidationTests: XCTestCase {
    func testNameMustContainNonWhitespaceCharacters() {
        XCTAssertFalse(BookingFormValidation.isValidName(""))
        XCTAssertFalse(BookingFormValidation.isValidName(" \n\t "))
        XCTAssertTrue(BookingFormValidation.isValidName("Ariya"))
    }

    func testEmailMustHaveLocalPartAndDottedDomain() {
        XCTAssertFalse(BookingFormValidation.isValidEmail(""))
        XCTAssertFalse(BookingFormValidation.isValidEmail("name@"))
        XCTAssertFalse(BookingFormValidation.isValidEmail("@example.com"))
        XCTAssertFalse(BookingFormValidation.isValidEmail("name@example"))
        XCTAssertFalse(BookingFormValidation.isValidEmail("name @example.com"))
        XCTAssertTrue(BookingFormValidation.isValidEmail("name@example.com"))
    }

    func testEmailMayHaveSurroundingWhitespace() {
        XCTAssertTrue(BookingFormValidation.isValidEmail("  name@example.com  "))
    }
}
