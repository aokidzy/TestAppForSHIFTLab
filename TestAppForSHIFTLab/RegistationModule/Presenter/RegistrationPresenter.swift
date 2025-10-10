import Foundation

protocol RegistrationViewProtocol: AnyObject {
    func showError(_ message: String)
    func registrationSucceeded(userStorage: UserStorageProtocol)
}

protocol RegistrationPresenterProtocol: AnyObject {
    init(view: RegistrationViewProtocol, userStorage: UserStorageProtocol)
    func registerUser(name: String, surname: String, dateOfBirth: String, password: String, confirmPassword: String)
}

final class RegistrationPresenter: RegistrationPresenterProtocol {
    private weak var view: RegistrationViewProtocol?
    private let userStorage: UserStorageProtocol
    
    init(view: RegistrationViewProtocol, userStorage: UserStorageProtocol) {
        self.view = view
        self.userStorage = userStorage
    }
    
    func registerUser(name: String, surname: String, dateOfBirth: String, password: String, confirmPassword: String) {
        let specialCharacters = CharacterSet(charactersIn: "\\!@#$%^&*()_+-={}[]|:;\"'<>.,?/~`")
        let uppercaseLetters = CharacterSet.uppercaseLetters
        let lowercaseLetters = CharacterSet.lowercaseLetters
        let digits = CharacterSet.decimalDigits
        
        
        let pattern = #"^[A-Za-z0-9\\!@#$%^&*()_+\-={}\[\]|:;'<>.,?/~`]+$"#
        guard password.range(of: pattern, options: .regularExpression) != nil else {
            view?.showError("Пароль должен содержать только латинские символы")
            return
        }
        
        guard name.count >= 2 && name.count <= 32 else {
            view?.showError("Имя должно содержать от 2 до 32 символов")
            return
        }
        
        guard surname.count >= 2 && surname.count <= 32 else {
            view?.showError("Фамилия должна содержать от 2 до 32 символов")
            return
        }
        
        guard password.count >= 6 && password.count <= 16 else {
            view?.showError("Пароль должен содержать от 6 до 16 символов")
            return
        }
        
        guard password.rangeOfCharacter(from: specialCharacters) != nil else {
            view?.showError("Пароль должен содержать хотя бы один специальный символ")
            return
        }
        
        guard password.rangeOfCharacter(from: uppercaseLetters) != nil else {
            view?.showError("Пароль должен содержать хотя бы одну заглавную букву")
            return
        }
        
        guard password.rangeOfCharacter(from: lowercaseLetters) != nil else {
            view?.showError("Пароль должен содержать хотя бы одну строчную букву")
            return
        }
        
        guard password.rangeOfCharacter(from: digits) != nil else {
            view?.showError("Пароль должен содержать хотя бы одну цифру")
            return
        }
        
        guard password == confirmPassword else {
            view?.showError("Пароли не совпадают")
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        guard formatter.date(from: dateOfBirth) != nil else {
            view?.showError("Некорректная дата рождения")
            return
        }
        
        userStorage.saveUserName(name)
        view?.registrationSucceeded(userStorage: userStorage)
    }
    
}
