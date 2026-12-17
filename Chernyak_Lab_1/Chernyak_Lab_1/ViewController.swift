import UIKit
import Security

class ViewController: UIViewController {
    
    lazy var loginTextField = makeTextField(
        placeHolder: "Логин",
        isSecure: false
    )
    
    lazy var passwordTextField = makeTextField(
        placeHolder: "Пароль",
        isSecure: true
    )
    
    let errorLabel = UILabel()
    var savedLogin: String? = nil
    var savedPassword: String? = nil
    
    lazy var authButton = makeAuthButton(titleAuth: "Зарегистрироваться")
    
    let logoImageView = UIImageView(image: UIImage(systemName: "shippingbox"))
        
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = AppPalette.background

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)

        logoImageView.contentMode = .scaleAspectFit
        logoImageView.tintColor = AppPalette.sand
        logoImageView.accessibilityLabel = "Каталог продуктов"

        errorLabel.text = "Введите логин и пароль"
        errorLabel.textColor = AppPalette.error
        errorLabel.font = .systemFont(ofSize: 14)
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true

        let stack = UIStackView(arrangedSubviews: [
            logoImageView, loginTextField, passwordTextField, authButton, errorLabel
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.setCustomSpacing(24, after: logoImageView)
        stack.setCustomSpacing(24, after: passwordTextField)
        let content = UIView()
        content.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(content)
        content.addSubview(stack)

        let preferredWidth = stack.widthAnchor.constraint(
            equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -40
        )
        preferredWidth.priority = .defaultHigh
        let preferredContentHeight = content.heightAnchor.constraint(equalTo: scrollView.frameLayoutGuide.heightAnchor)
        preferredContentHeight.priority = .defaultHigh

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            content.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            content.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            content.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            content.heightAnchor.constraint(greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor),
            stack.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: content.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: content.trailingAnchor, constant: -20),
            stack.widthAnchor.constraint(lessThanOrEqualToConstant: 420),
            preferredWidth,
            preferredContentHeight,
            stack.topAnchor.constraint(greaterThanOrEqualTo: content.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: content.bottomAnchor, constant: -24),
            logoImageView.heightAnchor.constraint(equalToConstant: 80),
            loginTextField.heightAnchor.constraint(equalToConstant: 50),
            passwordTextField.heightAnchor.constraint(equalToConstant: 50),
            authButton.heightAnchor.constraint(equalToConstant: 48)
        ])

        let status = loadCredentials()
        if status == errSecSuccess {
            authButton.setTitle("Войти", for: .normal)
        } else if status == errSecItemNotFound {
            authButton.setTitle("Зарегистрироваться", for: .normal)
        } else {
            errorLabel.text = "Не удалось прочитать учётную запись"
            errorLabel.isHidden = false
            print(status)
            authButton.isEnabled = false
        }

    }
    
    func makeTextField(placeHolder: String, isSecure: Bool) -> UITextField {
        let field = UITextField()
        field.attributedPlaceholder = NSAttributedString(string: placeHolder, attributes: [.foregroundColor: AppPalette.muted])
        field.borderStyle = .none
        field.backgroundColor = AppPalette.cream
        field.textColor = AppPalette.ink
        field.tintColor = AppPalette.ink
        field.font = .systemFont(ofSize: 16)
        field.layer.cornerRadius = 12
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 1))
        field.leftViewMode = .always
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.isSecureTextEntry = isSecure
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }
    
    func makeAuthButton(titleAuth: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(titleAuth, for: .normal)
        button.backgroundColor = AppPalette.sand
        button.setTitleColor(AppPalette.ink, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        let action = UIAction { [weak self] _ in
            self?.handleAuthButtonTap()
        }

        button.addAction(action, for: .touchUpInside)
        return button
    }

    func checkEntry(enteredLogin: String, enteredPassword: String, savedLogin: String, savedPassword: String) -> Bool {
        return (enteredLogin == savedLogin) && (enteredPassword == savedPassword)
    }
    
    func handleAuthButtonTap() {
        let login = loginTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        if login.isEmpty || password.isEmpty {
            errorLabel.text = "Введите логин и пароль"
            errorLabel.isHidden = false
        } else {
            errorLabel.isHidden = true
            if let storedLogin = savedLogin,
                let storedPassword = savedPassword {
                let result = checkEntry(
                    enteredLogin: login,
                    enteredPassword: password,
                    savedLogin: storedLogin,
                    savedPassword: storedPassword)
                
                if result == true {
                    openProductsScreen()
                    print("Вход выполнен")
                } else {
                    errorLabel.text = "Неверный логин или пароль"
                    errorLabel.isHidden = false
                }
            } else {
                let status = saveCredentials(login: login, password: password)
                if status == errSecSuccess {
                    savedLogin = login
                    savedPassword = password
                    authButton.setTitle("Войти", for: .normal)
                    loginTextField.text = ""
                    passwordTextField.text = ""
                    openProductsScreen()
                    print("Регистрация выполнена")
                } else {
                    errorLabel.text = "Не удалось сохранить учётную запись"
                    errorLabel.isHidden = false
                    print(status)
                }
            }
        }
    }
    
    func saveCredentials(login: String, password: String) -> OSStatus {
        let passwordData = Data(password.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "ChernyakLab1.auth",
            kSecAttrAccount as String: login,
            kSecValueData as String: passwordData,
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status
    }
    
    func loadCredentials() -> OSStatus {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "ChernyakLab1.auth",
            kSecMatchLimit as String: kSecMatchLimitOne,
            kSecReturnAttributes as String: true,
            kSecReturnData as String: true
        ]
        
        var result: CFTypeRef? = nil
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status != errSecSuccess {
            return status
        }
        
        if let item = result as? [String: Any],
           let login = item[kSecAttrAccount as String] as? String,
           let passwordData = item[kSecValueData as String] as? Data,
           let password = String(data: passwordData, encoding: .utf8){
            savedLogin = login
            savedPassword = password
            return errSecSuccess
        } else {
            return errSecDecode
        }
    }
    
    func deleteCredentials() -> OSStatus {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "ChernyakLab1.auth"
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status
    }
    
    func handlerReset() -> Bool {
        let status = deleteCredentials()
        if status == errSecSuccess || status == errSecItemNotFound {
            savedLogin = nil
            savedPassword = nil
            loginTextField.text = ""
            passwordTextField.text = ""
            errorLabel.isHidden = true
            authButton.setTitle("Зарегистрироваться", for: .normal)
            return true
        } else {
            print(status)
            return false
        }
    }
    
    func handlerLogout() {
        loginTextField.text = ""
        passwordTextField.text = ""
        errorLabel.isHidden = true
        authButton.setTitle("Войти", for: .normal)
        dismiss(animated: true)
    }

    func openProductsScreen(){
        view.endEditing(true)
        
        let productsController = ProductsViewController()
        productsController.modalPresentationStyle = .fullScreen
        productsController.onLogout = { [weak self] in
            self?.handlerLogout()
        }
        productsController.onReset = { [weak self] in
            guard let self = self, self.handlerReset() else { return false }
            self.dismiss(animated: true)
            return true
        }
        present(productsController, animated: true)
    }

}
