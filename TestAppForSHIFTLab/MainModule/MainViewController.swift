import UIKit

final class MainViewController: UIViewController {

    // MARK: - Properties
    var presenter: MainPresenterProtocol!

    // MARK: - UI Elements
    private lazy var tableView: UITableView = {
        let table = UITableView()
        table.dataSource = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "ProductCell")
        table.translatesAutoresizingMaskIntoConstraints = false
        return table
    }()

    private lazy var greetingButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Приветствие", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = scaledWidth(20)
        button.titleLabel?.font = .systemFont(ofSize: scaledWidth(18), weight: .semibold)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapGreetingButton), for: .touchUpInside)
        return button
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        presenter.fetchProducts()
    }
}

// MARK: - Scaling Helpers
private extension MainViewController {
    func scaledHeight(_ base: CGFloat) -> CGFloat {
        UIScreen.main.bounds.height / 812 * base
    }
    
    func scaledWidth(_ base: CGFloat) -> CGFloat {
        UIScreen.main.bounds.width / 375 * base
    }
}

// MARK: - Actions
private extension MainViewController {
    @objc func didTapGreetingButton() {
        let username = presenter.userName()
        let alert = UIAlertController(title: "Приветствие", message: "Привет, \(username)!", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - Setup UI
private extension MainViewController {
    func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(tableView)
        view.addSubview(greetingButton)

        NSLayoutConstraint.activate([
            greetingButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            greetingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: scaledHeight(-20)),
            greetingButton.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.85),
            greetingButton.heightAnchor.constraint(equalToConstant: scaledHeight(55)),

            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: scaledHeight(20)),
            tableView.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor),
            tableView.bottomAnchor.constraint(equalTo: greetingButton.topAnchor, constant: -scaledHeight(20))
        ])
    }
}

// MARK: - UITableViewDataSource
extension MainViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        presenter.products.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let product = presenter.products[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProductCell")
        
        let title = NSAttributedString(string: product.title + "\n", attributes: [.font: UIFont.systemFont(ofSize: scaledWidth(16), weight: .medium)])
        let price = NSAttributedString(string: "$\(product.price)\n", attributes: [.font: UIFont.systemFont(ofSize: scaledWidth(13), weight: .semibold), .foregroundColor: UIColor.systemGreen])
        let description = NSAttributedString(string: product.description, attributes: [.font: UIFont.systemFont(ofSize: scaledWidth(11)), .foregroundColor: UIColor.secondaryLabel])
        
        let combined = NSMutableAttributedString()
        combined.append(title)
        combined.append(price)
        combined.append(description)
        
        cell!.textLabel?.numberOfLines = 6
        cell!.textLabel?.attributedText = combined

        return cell!
    }
}

// MARK: - MainViewProtocol
extension MainViewController: MainViewProtocol {
    func reloadData() {
        tableView.reloadData()
    }

    func showError(message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
