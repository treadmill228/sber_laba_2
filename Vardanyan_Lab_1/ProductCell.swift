import UIKit

class ProductCell: UICollectionViewCell {
    
    let titleLabel = UILabel()
    let priceLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = 12

        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.numberOfLines = 2
        titleLabel.textColor = AppPalette.ink
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: 12
            ),
            titleLabel.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: 12
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -12
            )
        ])
        
        priceLabel.font = .systemFont(ofSize: 14)
        priceLabel.textColor = AppPalette.muted
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(priceLabel)
        NSLayoutConstraint.activate([
            priceLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 8
            ),
            priceLabel.leadingAnchor.constraint(
                equalTo: titleLabel.leadingAnchor
            ),
            priceLabel.trailingAnchor.constraint(
                equalTo: titleLabel.trailingAnchor
            ),
            priceLabel.bottomAnchor.constraint(
                lessThanOrEqualTo: contentView.bottomAnchor,
                constant: -12
            )
        ])
        
    }
    
    func configure(product: Product, color: UIColor){
        titleLabel.text = product.title
        priceLabel.text = "Цена: \(product.price)"
        contentView.backgroundColor = color
    }
    
    required init?(coder: NSCoder) {
        fatalError("Создание из storyboard не поддерживается")
    }
}
