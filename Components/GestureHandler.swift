import UIKit
import SwiftUI

class GestureHandler: ObservableObject {
    @Published var isControlPanelVisible = false
    @Published var isHidden = false

    private weak var targetView: UIView?
    private var initialPosition: CGPoint = .zero

    func makePanGesture(on view: UIView, onUpdate: @escaping (CGPoint) -> Void) -> UIPanGestureRecognizer {
        let gesture = UIPanGestureRecognizer { [weak self] gesture in
            guard let self = self else { return }

            let translation = gesture.translation(in: view.superview)

            switch gesture.state {
            case .began:
                self.initialPosition = view.center
                self.objectWillChange.send()

            case .changed:
                let newPosition = CGPoint(
                    x: self.initialPosition.x + translation.x,
                    y: self.initialPosition.y + translation.y
                )
                view.center = newPosition
                onUpdate(newPosition)

            case .ended:
                break

            default:
                break
            }
        }
        return gesture
    }

    func makeDoubleTapGesture(onToggle: @escaping () -> Void) -> UITapGestureRecognizer {
        let gesture = UITapGestureRecognizer { [weak self] _ in
            self?.isControlPanelVisible.toggle()
            onToggle()
        }
        gesture.numberOfTapsRequired = 2
        return gesture
    }

    func makeThreeFingerTapGesture(onToggle: @escaping () -> Void) -> UITapGestureRecognizer {
        let gesture = UITapGestureRecognizer { [weak self] _ in
            self?.isHidden.toggle()
            onToggle()
        }
        gesture.numberOfTouchesRequired = 3
        return gesture
    }
}
