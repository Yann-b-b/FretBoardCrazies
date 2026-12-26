#if os(iOS)
import SwiftUI
import UIKit.UIGestureRecognizerSubclass

struct TouchIndicatorInstaller: UIViewRepresentable {
    func makeUIView(context: Context) -> TouchIndicatorAnchorView {
        TouchIndicatorAnchorView()
    }

    func updateUIView(_ anchor: TouchIndicatorAnchorView, context: Context) {}
}

final class TouchIndicatorAnchorView: UIView {
    private let recognizer = TouchIndicatorRecognizer()

    override func didMoveToWindow() {
        super.didMoveToWindow()
        recognizer.view?.removeGestureRecognizer(recognizer)
        window?.addGestureRecognizer(recognizer)
    }
}

final class TouchIndicatorRecognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {
    private static let ringDiameter: CGFloat = 52
    private static let dotDiameter: CGFloat = 22
    private static let ringWidth: CGFloat = 3
    private static let shownSeconds: TimeInterval = 0.45
    private static let fadeSeconds: TimeInterval = 0.3

    private var marks: [UITouch: UIView] = [:]

    init() {
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        delegate = self
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        guard let window = view else { return }
        for touch in touches {
            let mark = Self.makeMark()
            mark.center = touch.location(in: window)
            window.addSubview(mark)
            marks[touch] = mark
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        for touch in touches {
            marks[touch]?.center = touch.location(in: view)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        fadeOutMarks(of: touches)
        state = .failed
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        fadeOutMarks(of: touches)
        state = .failed
    }

    func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        true
    }

    private func fadeOutMarks(of touches: Set<UITouch>) {
        for touch in touches {
            guard let mark = marks.removeValue(forKey: touch) else { continue }
            UIView.animate(
                withDuration: Self.fadeSeconds,
                delay: Self.shownSeconds,
                animations: { mark.alpha = 0 },
                completion: { _ in mark.removeFromSuperview() }
            )
        }
    }

    private static func makeMark() -> UIView {
        let ring = UIView(frame: CGRect(x: 0, y: 0, width: ringDiameter, height: ringDiameter))
        ring.isUserInteractionEnabled = false
        ring.layer.cornerRadius = ringDiameter / 2
        ring.layer.borderWidth = ringWidth
        ring.layer.borderColor = UIColor.white.cgColor
        ring.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        ring.layer.shadowColor = UIColor.black.cgColor
        ring.layer.shadowOpacity = 0.45
        ring.layer.shadowRadius = 3
        ring.layer.shadowOffset = .zero
        let dot = UIView(frame: CGRect(x: 0, y: 0, width: dotDiameter, height: dotDiameter))
        dot.center = CGPoint(x: ringDiameter / 2, y: ringDiameter / 2)
        dot.layer.cornerRadius = dotDiameter / 2
        dot.backgroundColor = UIColor.systemOrange
        dot.layer.borderWidth = ringWidth / 2
        dot.layer.borderColor = UIColor.white.cgColor
        ring.addSubview(dot)
        return ring
    }
}
#endif
