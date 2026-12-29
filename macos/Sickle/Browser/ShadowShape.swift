import QuartzCore

extension CALayer {
    /// Gives a rounded card's shadow its shape outright. Left to work it out, Core
    /// Animation renders the card offscreen on every frame the window composites,
    /// which is every frame of a page scroll.
    func shapeShadow(cornerRadius: Double) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        shadowPath = CGPath(
            roundedRect: bounds,
            cornerWidth: cornerRadius,
            cornerHeight: cornerRadius,
            transform: nil
        )
        CATransaction.commit()
    }
}
