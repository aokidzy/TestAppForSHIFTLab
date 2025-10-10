import XCTest
@testable import TestAppForSHIFTLab

// MARK: - Mock View
final class MockRegistrationView: RegistrationViewProtocol {
    var errorMessage: String?
    var registrationSucceededCalled = false

    func showError(_ message: String) {
        errorMessage = message
    }

    func registrationSucceeded(userStorage: any UserStorageProtocol) {
        registrationSucceededCalled = true
    }
}

// MARK: - Mock Storage
final class MockUserStorage: UserStorageProtocol {
    var savedName: String?

    func saveUserName(_ name: String) {
        savedName = name
    }

    func getUserName() -> String? {
        return savedName
    }
}

// MARK: - Tests
final class RegistrationPresenterTests: XCTestCase {

    var view: MockRegistrationView!
    var storage: MockUserStorage!
    var presenter: RegistrationPresenter!

    override func setUp() {
        super.setUp()
        view = MockRegistrationView()
        storage = MockUserStorage()
        presenter = RegistrationPresenter(view: view, userStorage: storage)
    }

    override func tearDown() {
        view = nil
        storage = nil
        presenter = nil
        super.tearDown()
    }

    // MARK: - Tests
    
    //MARK: - name and surname
    func testEmptyName() {
        presenter.registerUser(name: "", surname: "Brody", dateOfBirth: "01.01.2000", password: "Abc123!", confirmPassword: "Abc123!")
        XCTAssertEqual(view.errorMessage, "Имя должно содержать от 2 до 32 символов")
    }

    func testShortSurname() {
        presenter.registerUser(name: "Jason", surname: "B", dateOfBirth: "01.01.2000", password: "Abc123!", confirmPassword: "Abc123!")
        XCTAssertEqual(view.errorMessage, "Фамилия должна содержать от 2 до 32 символов")
    }
    
    //MARK: - password
    func testShortPassword() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "Ab1!", confirmPassword: "Ab1!")
        XCTAssertEqual(view.errorMessage, "Пароль должен содержать от 6 до 16 символов")
    }

    func testPasswordWithoutSpecialCharacter() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "Abc1234", confirmPassword: "Abc1234")
        XCTAssertEqual(view.errorMessage, "Пароль должен содержать хотя бы один специальный символ")
    }

    func testPasswordWithoutUppercase() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "abc123!", confirmPassword: "abc123!")
        XCTAssertEqual(view.errorMessage, "Пароль должен содержать хотя бы одну заглавную букву")
    }

    func testPasswordWithoutLowercase() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "ABC123!", confirmPassword: "ABC123!")
        XCTAssertEqual(view.errorMessage, "Пароль должен содержать хотя бы одну строчную букву")
    }

    func testPasswordWithoutDigit() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "Abcdef!", confirmPassword: "Abcdef!")
        XCTAssertEqual(view.errorMessage, "Пароль должен содержать хотя бы одну цифру")
    }

    func testPasswordsDoNotMatch() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "Abc123!", confirmPassword: "Abc1234!")
        XCTAssertEqual(view.errorMessage, "Пароли не совпадают")
    }

    //MARK: - DATE
    func testInvalidDateFormat() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "2000-01-01", password: "Abc123!", confirmPassword: "Abc123!")
        XCTAssertEqual(view.errorMessage, "Некорректная дата рождения")
    }

    func testValidData() {
        presenter.registerUser(name: "Jason", surname: "Brody", dateOfBirth: "01.01.2000", password: "Abc123!", confirmPassword: "Abc123!")
        XCTAssertTrue(view.registrationSucceededCalled)
        XCTAssertEqual(storage.savedName, "Jason")
        XCTAssertNil(view.errorMessage)
    }
}
