//
//  GradientView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 17/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
class GradientView : UIView {
    
    var endPoint:CGFloat?
    var duration:Double?
    var isSolidFill = false
    
    override class var layerClass : AnyClass { return CAGradientLayer.self }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder:aDecoder)
    }
    
    func setColor(colorArray: [CGColor], endPoint: CGFloat = 0.85, duration: Double, isSolidFill: Bool){
        let lay = self.layer as! CAGradientLayer
        lay.type = .axial
        lay.colors = colorArray
        self.endPoint = endPoint
        self.duration = duration
        self.isSolidFill = isSolidFill
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        let shape = CAShapeLayer()
        shape.frame = self.bounds
        shape.strokeColor = UIColor.yellow.cgColor
        shape.fillColor = UIColor.clear.cgColor
        let b = UIBezierPath(ovalIn: shape.frame.inset(by: UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)))
        shape.path = b.cgPath
        shape.lineWidth = 8
        shape.lineCap = .round
        shape.strokeStart = 0.15
        shape.strokeEnd = endPoint ?? 0.85
        shape.anchorPoint = CGPoint(x: 0.5, y: 0.5)
        shape.transform = CATransform3DMakeRotation(.pi/2, 0, 0, 1)
        self.layer.mask = shape
        
        
        if isSolidFill == false {
            //animation
            let animation : CABasicAnimation = CABasicAnimation(keyPath: "strokeEnd")
            animation.fromValue = 0.15
            animation.toValue = endPoint ?? 0.85
            animation.duration = 0
            animation.duration = 1.5 * (duration ?? 0.0)
            CATransaction.setCompletionBlock({ })
            shape.add(animation, forKey: "myStroke")
            CATransaction.commit()
            self.layer.mask = shape
        }
    }
}
