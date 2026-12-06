import SwiftUI

public extension Image {
    static let symbolBsuirLogo = Image("bsuir.logo.fill", bundle: .module)
    static let bsuirLogo = Image(uiImage: UIImage.bsuirLogo ?? UIImage())
}

private extension UIImage {
    static let bsuirLogo = UIImage(named: "bsuir.logo.fill", in: .module, with: nil)?
        .withRenderingMode(.alwaysTemplate)
}
