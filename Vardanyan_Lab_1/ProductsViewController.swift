import UIKit
import SwiftUI

class ProductsViewController: UIViewController {
    
    let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    let profileButton = UIButton(type: .system)
    
    let sortButton = UIButton(type: .system)
    
    var onLogout: (() -> Void)?
    var onReset: (() -> Bool)?
    
    var orangeProducts: [Product] = []
    var filteredOrangeProducts: [Product] = []
    var greenProducts: [Product] = []
    var isAscending = true // true - цена возрастает (для сортировки), false - убывает
    let sortOrderKey = "сортировка товаров по возрастанию"
    
    var searchTextField = UITextField()
    let searchButton = UIButton(type: .system)
    
    let loadingErrorLabel = UILabel()
    let retryButton = UIButton(type: .system)
    var loadingTask: Task<Void, Never>?
    
    
    lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: makeLayout()
    )
    
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        let safeArea = view.safeAreaLayoutGuide
        
        if let savedDirection = UserDefaults.standard.object(
            forKey: sortOrderKey
        ) as? Bool {
            isAscending = savedDirection
        }
        
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.color = AppPalette.sand
        view.backgroundColor = AppPalette.background
        
        view.addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            loadingIndicator.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            )
        ])
        
        profileButton.setTitle("Профиль", for: .normal)
        profileButton.setTitleColor(AppPalette.sand, for: .normal)
        profileButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        profileButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(profileButton)
        NSLayoutConstraint.activate([
            profileButton.topAnchor.constraint(
                equalTo: safeArea.topAnchor,
                constant: 8
            ),
            profileButton.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: 16
            ),
            profileButton.widthAnchor.constraint(
                equalToConstant: 80
            ),
            profileButton.heightAnchor.constraint(
                equalToConstant: 44
            )
        ])
        let action = UIAction { [weak self] _ in
            self?.openProfile()
        }

        profileButton.addAction(action, for: .touchUpInside)
        
        searchTextField.attributedPlaceholder = NSAttributedString(string: "Поиск", attributes: [.foregroundColor: AppPalette.muted])
        searchTextField.borderStyle = .none
        searchTextField.backgroundColor = AppPalette.cream
        searchTextField.textColor = AppPalette.ink
        searchTextField.tintColor = AppPalette.ink
        searchTextField.layer.cornerRadius = 10
        searchTextField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        searchTextField.leftViewMode = .always
        searchTextField.autocorrectionType = .no
        searchTextField.autocapitalizationType = .none
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        
        
        searchButton.setTitle("Поиск", for: .normal)
        searchButton.backgroundColor = AppPalette.sand
        searchButton.setTitleColor(AppPalette.ink, for: .normal)
        searchButton.layer.cornerRadius = 10
        searchButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(searchButton)
        searchAction()
        searchButton.addAction(UIAction { [weak self] _ in
            self?.handleSearchTap()
        }, for: .touchUpInside)
        view.addSubview(searchTextField)
        NSLayoutConstraint.activate([
            searchTextField.topAnchor.constraint(
                equalTo: profileButton.bottomAnchor,
                constant: 12
            ),
            searchTextField.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: 16
            ),
            searchTextField.trailingAnchor.constraint(
                equalTo: searchButton.leadingAnchor,
                constant: -8
            ),
            searchTextField.heightAnchor.constraint(
                equalToConstant: 44
            ),

            searchButton.centerYAnchor.constraint(
                equalTo: searchTextField.centerYAnchor
            ),
            searchButton.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),
            searchButton.widthAnchor.constraint(
                equalToConstant: 70
            ),
            searchButton.heightAnchor.constraint(
                equalToConstant: 44
            )
        ])
        
        loadingErrorLabel.text = "Не удалось загрузить продукты. Попробуйте ещё раз."
        loadingErrorLabel.textColor = AppPalette.error
        loadingErrorLabel.textAlignment = .center
        loadingErrorLabel.isHidden = true
        loadingErrorLabel.translatesAutoresizingMaskIntoConstraints = false
        loadingErrorLabel.numberOfLines = 0
        view.addSubview(loadingErrorLabel)
        NSLayoutConstraint.activate([
            loadingErrorLabel.centerYAnchor.constraint(
                equalTo: view.centerYAnchor
            ),
            loadingErrorLabel.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor,
                constant: 20
            ),
            loadingErrorLabel.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -20
            )
        ])
        
        if isAscending == true {sortButton.setTitle("Цена: по возрастанию", for: .normal)}
        else {sortButton.setTitle("Цена: по убыванию", for: .normal)}
        sortButton.setTitleColor(AppPalette.sand, for: .normal)
        sortButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sortButton)
        NSLayoutConstraint.activate([
            sortButton.centerYAnchor.constraint(
                equalTo: profileButton.centerYAnchor
            ),
            sortButton.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor,
                constant: -16
            ),
            sortButton.heightAnchor.constraint(
                equalToConstant: 44
            )
        ])
        let sortAction = UIAction { [weak self] _ in
            self?.handleSortTap()
        }

        sortButton.addAction(sortAction, for: .touchUpInside)
        
        retryButton.setTitle("Загрузить ещё раз", for: .normal)
        retryButton.setTitleColor(AppPalette.sand, for: .normal)
        retryButton.isHidden = true
        retryButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(retryButton)
        NSLayoutConstraint.activate([
            retryButton.topAnchor.constraint(
                equalTo: loadingErrorLabel.bottomAnchor,
                constant: 16
            ),
            retryButton.centerXAnchor.constraint(
                equalTo: view.centerXAnchor
            ),
            retryButton.heightAnchor.constraint(
                equalToConstant: 44
            )
        ])
        let retryAction = UIAction { [weak self] _ in
            self?.loadProducts()
        }
        retryButton.addAction(retryAction, for: .touchUpInside)
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = AppPalette.background
        collectionView.isHidden = true
        collectionView.register(
            ProductCell.self,
            forCellWithReuseIdentifier: "ProductCell"
        )
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(
                equalTo: searchTextField.bottomAnchor,
                constant: 12
            ),
            collectionView.leadingAnchor.constraint(
                equalTo: safeArea.leadingAnchor
            ),
            collectionView.trailingAnchor.constraint(
                equalTo: safeArea.trailingAnchor
            ),
            collectionView.bottomAnchor.constraint(
                equalTo: safeArea.bottomAnchor
            )
        ])
        
        collectionView.dataSource = self
        
        loadProducts()
    }
    
    func loadProducts() {
        loadingTask?.cancel()
        loadingErrorLabel.isHidden = true
        retryButton.isHidden = true
        collectionView.isHidden = true
        sortButton.isHidden = true
        searchTextField.isHidden = true
        searchButton.isHidden = true
        sortButton.isEnabled = false
        searchTextField.isEnabled = false
        searchButton.isEnabled = false
        
        loadingIndicator.startAnimating()
        loadingTask = Task {
            do {
                let products_first = try await fetchProducts(skip: 0)
                let products_second = try await fetchProducts(skip: 10)
                try Task.checkCancellation()
                orangeProducts = products_first
                filteredOrangeProducts = orangeProducts
                greenProducts = products_second
                sortButton.isHidden = false
                searchTextField.isHidden = false
                searchButton.isHidden = false
                sortButton.isEnabled = true
                searchTextField.isEnabled = true
                searchButton.isEnabled = true
                sortGreenProducts()
                collectionView.reloadData() // обновляет данные карточек после сортировки массива
                collectionView.isHidden = false
                loadingIndicator.stopAnimating()
                print(greenProducts.count, orangeProducts.count)
                
                
            } catch {
                if Task.isCancelled {
                    return
                }
                loadingIndicator.stopAnimating()
                retryButton.isHidden = false
                loadingErrorLabel.isHidden = false
                print(error.localizedDescription)
            }
        }
 
        
    }
    
    func searchAction() {
            searchTextField.addTarget(self, action: #selector(onEveryKeyPress(_:)), for: .editingChanged)
    }
    
    @objc func onEveryKeyPress(_ sender: UITextField) {
        filterOrangeProducts(query: sender.text ?? "")
    }

    func openProfile() {
        view.endEditing(true)
        let profile = ProfileView(
            onBack: { [weak self] in self?.dismiss(animated: true) },
            onLogout: { [weak self] in self?.handleLogoutTap() },
            onReset: { [weak self] in self?.handleResetTap() ?? false }
        )
        let controller = UIHostingController(rootView: profile)
        controller.modalPresentationStyle = .fullScreen
        present(controller, animated: true)
    }

    func clearProducts() {
        loadingTask?.cancel()
        loadingTask = nil
        orangeProducts.removeAll()
        filteredOrangeProducts.removeAll()
        greenProducts.removeAll()
        loadingIndicator.stopAnimating()
        collectionView.reloadData()
    }

    func handleLogoutTap() {
        clearProducts()
        onLogout?()
    }

    func handleResetTap() -> Bool {
        guard onReset?() == true else { return false }
        clearProducts()
        UserDefaults.standard.removeObject(forKey: sortOrderKey)
        ProfileStorage.clear()
        return true
    }

    func fetchProducts(skip: Int) async throws -> [Product] {
        let address = "https://dummyjson.com/products?limit=10&skip=\(skip)"
        guard let url = URL(string: address) else {
            throw URLError(.badURL)
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(
            ProductsResponse.self,
            from: data
        )
        return decoded.products
    }
    
    func makeLayout() -> UICollectionViewCompositionalLayout {
        let layout = UICollectionViewCompositionalLayout {
            sectionIndex, _ in

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .fractionalHeight(1.0)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)

            let groupSize: NSCollectionLayoutSize
            if sectionIndex == 0 {
                groupSize = NSCollectionLayoutSize(
                    widthDimension: .absolute(160),
                    heightDimension: .absolute(120)
                )
            } else {
                groupSize = NSCollectionLayoutSize(
                    widthDimension: .fractionalWidth(1.0),
                    heightDimension: .absolute(100)
                )
            }
            
            let group = NSCollectionLayoutGroup.horizontal(
                layoutSize: groupSize,
                subitems: [item]
            )
            
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 12
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 12,
                leading: 16,
                bottom: 12,
                trailing: 16
            )
            
            if sectionIndex == 0 {
                section.orthogonalScrollingBehavior = .continuous
            }

            return section
        }

        return layout
    }
}

extension ProductsViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    func collectionView( // Сколько элементов в секции?
        _ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            if section == 0 {
                return filteredOrangeProducts.count
            } else {
                return greenProducts.count
            }
    }
    func collectionView( // Дай ячейку на указанной позиции.
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "ProductCell",
            for: indexPath
        ) as! ProductCell

        if indexPath.section == 0 {
            cell.configure(
                product: filteredOrangeProducts[indexPath.item],
                color: AppPalette.orangeCard
            )
        } else {
            cell.configure(
                product: greenProducts[indexPath.item],
                color: AppPalette.greenCard
            )
        }

        return cell
    }
    
    func sortGreenProducts() {
        if isAscending == true {
            greenProducts.sort { first, second in
                return first.price < second.price
            }
        } else {
            greenProducts.sort { first, second in
                return first.price > second.price
            }
        }
    }
    
    func handleSortTap() {
        isAscending.toggle() // переворачивает значение Bool
        UserDefaults.standard.set(isAscending, forKey: sortOrderKey)
        sortGreenProducts()
        if isAscending == true {sortButton.setTitle("Цена: по возрастанию", for: .normal)}
        else {sortButton.setTitle("Цена: по убыванию", for: .normal)}
        collectionView.reloadData()
    }
    
    func filterOrangeProducts(query: String) {
        if query.isEmpty {
            filteredOrangeProducts = orangeProducts
        } else {
            filteredOrangeProducts = orangeProducts.filter { product in
                return product.title.localizedCaseInsensitiveContains(query)
            }
        }
        collectionView.reloadData()
    }
    
    func handleSearchTap() {
        let query = searchTextField.text ?? ""
        filterOrangeProducts(query: query)
        view.endEditing(true)
    }
}
