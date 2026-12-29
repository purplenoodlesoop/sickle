import QuartzCore

enum Motion {
    /// The curves the Flutter side uses, easeOutCubic and easeInCubic, so native and
    /// Flutter motion move as one.
    static let out = CAMediaTimingFunction(controlPoints: 0.215, 0.61, 0.355, 1)
    static let `in` = CAMediaTimingFunction(controlPoints: 0.55, 0.055, 0.675, 0.19)

    static func scaling(
        from start: Double,
        to end: Double,
        over duration: Double,
        in size: CGSize,
        anchor: CGPoint = CGPoint(x: 0.5, y: 0.5)
    ) -> CABasicAnimation {
        let about = { (scale: Double) in
            CATransform3DConcat(
                CATransform3DMakeScale(scale, scale, 1),
                CATransform3DMakeTranslation(
                    size.width * (1 - scale) * anchor.x, size.height * (1 - scale) * anchor.y, 0
                )
            )
        }
        let animation = CABasicAnimation(keyPath: "transform")
        animation.fromValue = about(start)
        animation.toValue = about(end)
        animation.duration = duration
        animation.timingFunction = end > start ? Motion.out : Motion.in
        animation.fillMode = .forwards
        animation.isRemovedOnCompletion = end > start
        return animation
    }

    static func crossFade(
        _ layer: CALayer,
        _ key: String,
        from old: Any?,
        to new: Any?,
        over duration: Double
    ) {
        layer.setValue(new, forKeyPath: key)
        guard let old else { return }
        let animation = CABasicAnimation(keyPath: key)
        animation.fromValue = old
        animation.toValue = new
        animation.duration = duration
        animation.timingFunction = Motion.out
        layer.add(animation, forKey: "crossFade." + key)
    }
}
