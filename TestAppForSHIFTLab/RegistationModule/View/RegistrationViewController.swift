import UIKit

final class RegistrationViewController: UIViewController {
    
    // MARK: - Properties
    var presenter: RegistrationPresenterProtocol!
    
    private let datePicker = UIDatePicker()
    
    // MARK: - UI Elements
    private lazy var registrationLabel: UILabel = {
        let label = UILabel()
        label.text = "Регистрация"
        label.textColor = .label
        label.font = .systemFont(ofSize: scaledWidth(34), weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var dateOfBirthTextField: UITextField = {
        let tf = makeTextField(placeholder: "Дата рождения")
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.maximumDate = Date()
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)
        tf.inputView = datePicker
        tf.inputAccessoryView = makeToolbar()
        return tf
    }()
    
    lazy var textFieldsStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            makeTextField(placeholder: "Имя"),
            makeTextField(placeholder: "Фамилия"),
            dateOfBirthTextField,
            makeTextField(placeholder: "Пароль", isSecure: true),
            makeTextField(placeholder: "Подтверждение пароля", isSecure: true, isLast: true)
        ])
        stack.axis = .vertical
        stack.spacing = scaledHeight(24)
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private lazy var registrationButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Зарегистрироваться", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: scaledWidth(18), weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = scaledWidth(20)
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.1
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(didTapRegistrationButtonAction), for: .touchUpInside)
        button.isEnabled = false
        button.alpha = 0.5
        return button
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupKeyboardNotifications()
    }
}

// MARK: - Scaling Helpers
private extension RegistrationViewController {
    func scaledHeight(_ base: CGFloat) -> CGFloat {
        UIScreen.main.bounds.height / 812 * base
    }
    
    func scaledWidth(_ base: CGFloat) -> CGFloat {
        UIScreen.main.bounds.width / 375 * base
    }
}

// MARK: - UI Setup
private extension RegistrationViewController {
    func setupUI() {
        view.addSubview(registrationLabel)
        view.addSubview(textFieldsStack)
        view.addSubview(registrationButton)
        
        navigationController?.setNavigationBarHidden(true, animated: false)
        navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        
        NSLayoutConstraint.activate([
            registrationLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            registrationLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: scaledHeight(30)),
            
            textFieldsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            textFieldsStack.topAnchor.constraint(equalTo: registrationLabel.bottomAnchor, constant: scaledHeight(50)),
            textFieldsStack.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor, multiplier: 0.75),
            
            registrationButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            registrationButton.topAnchor.constraint(equalTo: textFieldsStack.bottomAnchor, constant: scaledHeight(50)),
            registrationButton.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor, multiplier: 0.85),
            registrationButton.heightAnchor.constraint(equalToConstant: scaledHeight(55))
        ])
    }
    
    func makeTextField(placeholder: String, isSecure: Bool = false, isLast: Bool = false) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.textAlignment = .center
        textField.font = .systemFont(ofSize: scaledWidth(17))
        textField.adjustsFontSizeToFitWidth = true
        textField.minimumFontSize = scaledWidth(14)
        textField.layer.cornerRadius = scaledWidth(16)
        textField.backgroundColor = .secondarySystemBackground
        textField.layer.shadowColor = UIColor.black.cgColor
        textField.layer.shadowOpacity = 0.08
        textField.layer.shadowOffset = CGSize(width: 0, height: 1)
        textField.layer.shadowRadius = 3
        textField.heightAnchor.constraint(equalToConstant: scaledHeight(50)).isActive = true
        textField.translatesAutoresizingMaskIntoConstraints = false
        textField.delegate = self
        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        textField.returnKeyType = isLast ? .done : .next
        textField.isSecureTextEntry = isSecure
        if isSecure {
            textField.textContentType = .newPassword
            textField.autocorrectionType = .no
            textField.spellCheckingType = .no
            textField.autocapitalizationType = .none
            textField.passwordRules = nil
        }
        return textField
    }
    
    func makeToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let doneButton = UIBarButtonItem(title: "Готово", style: .plain, target: self, action: #selector(donePressed))
        let flex = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.setItems([flex, doneButton], animated: true)
        return toolbar
    }
}

// MARK: - Actions
private extension RegistrationViewController {
    @objc private func textFieldDidChange() {
        let allFilled = textFieldsStack.arrangedSubviews
            .compactMap { ($0 as? UITextField)?.text }
            .allSatisfy { !$0.isEmpty }

        registrationButton.isEnabled = allFilled
        registrationButton.alpha = allFilled ? 1.0 : 0.5
    }

    
    @objc func didTapRegistrationButtonAction() {
        let values = textFieldsStack.arrangedSubviews.compactMap { ($0 as? UITextField)?.text ?? "" }
        guard values.count == 5 else { return }
        
        presenter.registerUser(
            name: values[0],
            surname: values[1],
            dateOfBirth: values[2],
            password: values[3],
            confirmPassword: values[4]
        )
    }
    
    @objc func dateChanged() {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        dateOfBirthTextField.text = formatter.string(from: datePicker.date)
    }
    
    @objc func donePressed() {
        view.endEditing(true)
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }

        let keyboardHeight = keyboardFrame.height
        if view.frame.origin.y == 0 {
            UIView.animate(withDuration: 0.3) {
                self.view.frame.origin.y -= keyboardHeight / 2.5
            }
        }
    }

    @objc func keyboardWillHide(_ notification: Notification) {
        if view.frame.origin.y != 0 {
            UIView.animate(withDuration: 0.3) {
                self.view.frame.origin.y = 0
            }
        }
    }
}

// MARK: - Keyboard
private extension RegistrationViewController {
    func setupKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow),
                                               name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide),
                                               name: UIResponder.keyboardWillHideNotification, object: nil)
    }
}

// MARK: - UITextFieldDelegate
extension RegistrationViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case textFieldsStack.arrangedSubviews[0]:
            (textFieldsStack.arrangedSubviews[1] as? UITextField)?.becomeFirstResponder()
        case textFieldsStack.arrangedSubviews[1]:
            (textFieldsStack.arrangedSubviews[2] as? UITextField)?.becomeFirstResponder()
        case textFieldsStack.arrangedSubviews[2]:
            (textFieldsStack.arrangedSubviews[3] as? UITextField)?.becomeFirstResponder()
        case textFieldsStack.arrangedSubviews[3]:
            (textFieldsStack.arrangedSubviews[4] as? UITextField)?.becomeFirstResponder()
        default:
            textField.resignFirstResponder()
        }
        return true
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        view.endEditing(true)
    }
}

// MARK: - RegistrationViewProtocol
extension RegistrationViewController: RegistrationViewProtocol {
    func showError(_ message: String) {
        let alert = UIAlertController(title: "Ошибка", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    func registrationSucceeded(userStorage: UserStorageProtocol) {
        let mainViewController = ModuleBuilder.createMainModule(userStorage: userStorage)
        navigationController?.pushViewController(mainViewController, animated: true)
    }
}
