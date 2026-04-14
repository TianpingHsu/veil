import UIKit
import CoreImage

extension UIColor {
    var ciColor: CIColor {
        CIColor(color: self)
    }
}
