import UIKit

protocol Builder {
    static func createRegistrationModule() -> UIViewController
    static func createMainModule(userStorage: UserStorageProtocol) -> UIViewController
}

final class ModuleBuilder: Builder {
    static func createRegistrationModule() -> UIViewController {
        let userStorage = UserStorage()
        let view = RegistrationViewController()
        let presenter = RegistrationPresenter(view: view, userStorage: userStorage)
        view.presenter = presenter
        
        return view
    }
    
    static func createMainModule(userStorage: UserStorageProtocol) -> UIViewController {
            let view = MainViewController()
            let presenter = MainPresenter(view: view, userStorage: userStorage)
            view.presenter = presenter
            return view
        }
}
