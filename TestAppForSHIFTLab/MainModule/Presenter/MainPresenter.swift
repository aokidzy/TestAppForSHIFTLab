import Foundation

protocol MainViewProtocol: AnyObject {
    func reloadData()
    func showError(message: String)
}

protocol MainPresenterProtocol: AnyObject {
    var products: [Product] { get }
    init(view: MainViewProtocol, userStorage: UserStorageProtocol)
    func userName() -> String
    func fetchProducts()
}

final class MainPresenter: MainPresenterProtocol {
    private weak var view: MainViewProtocol?
    let userStorage: UserStorageProtocol
    var products: [Product] = []
    
    required init(view: MainViewProtocol, userStorage: UserStorageProtocol) {
        self.view = view
        self.userStorage = userStorage
    }
    
    func fetchProducts() {
        guard let url = URL(string: "https://fakestoreapi.com/products") else { return }
        
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.view?.showError(message: error.localizedDescription)
                }
                return
            }
            
            guard let data = data else { return }
            
            do {
                let products = try JSONDecoder().decode([Product].self, from: data)
                self.products = products
                
                DispatchQueue.main.async { self.view?.reloadData() }
            } catch {
                self.view?.showError(message: error.localizedDescription)
            }
        }
        task.resume()
    }

    func userName() -> String {
        return userStorage.getUserName() ?? "nil"
    }
}
