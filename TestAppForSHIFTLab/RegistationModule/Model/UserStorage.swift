import Foundation

protocol UserStorageProtocol {
    func saveUserName(_ name: String)
    func getUserName() -> String?
}

final class UserStorage: UserStorageProtocol {
    private let userDefaults = UserDefaults.standard
    
    func saveUserName(_ name: String) {
        userDefaults.set(name, forKey: "userName")
        userDefaults.set(true, forKey: "isLoggedIn")
    }
    
    func getUserName() -> String? {
        return userDefaults.string(forKey: "userName")
    }
}
