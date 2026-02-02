import CoreGraphics
import UIKit

extension CGImage {
    var uiImage: UIImage {
        UIImage(cgImage: self)
    }
}
