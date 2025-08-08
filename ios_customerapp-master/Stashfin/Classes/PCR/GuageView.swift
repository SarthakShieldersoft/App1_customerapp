//
//  GuageView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 27/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class GuageView: UIView {
    
    class colorArrayModel {
        let color: UIColor
        let startAngle: CGFloat
        
        init(color: UIColor, startAngle: CGFloat) {
            self.color = color
            self.startAngle = startAngle
        }
    }

    private let arcWidth: CGFloat = 20
    private let degreePerScore: CGFloat = (3 * .pi / 2) / 600
    private var score: CGFloat = 300
    private var needle: CAShapeLayer?
    
    override func draw(_ rect: CGRect) {
        drawArcGraph()
        self.needle = drawNeedle()
        drawNeedleCircle()
    }
    
    func setScoreAndDrawGauge(cibilScore: Int) {
        self.score = CGFloat(integerLiteral: cibilScore)
        
        if let animatingNeedle = needle {
            animate(triangleLayer: animatingNeedle, fromValue: .pi / 4, toValue: degreePerScore * score - .pi / 2, duration: 1) {}
        }
    }
    
    private func drawArcGraph(){
        for ranges in getColorArray() {
            CreateArcs(color: ranges.color, startAngle: ranges.startAngle * degreePerScore )
        }
    }
    private func getColorArray() -> [colorArrayModel] {
        var arr = [colorArrayModel]()
        
        arr.append(colorArrayModel(color: Color.PCR_GAUGE_RED, startAngle: 300))
        arr.append(colorArrayModel(color: Color.PCR_GAUGE_ORANGE, startAngle: 550))
        arr.append(colorArrayModel(color: Color.PCR_GAUGE_YELLOW, startAngle: 650))
        arr.append(colorArrayModel(color: Color.PCR_GAUGE_LIGHT_GREEN, startAngle: 700))
        arr.append(colorArrayModel(color: Color.PCR_GAUGE_DARK_GREEN, startAngle: 750))
        
        return arr
    }
    
    private func CreateArcs(color: UIColor, startAngle: CGFloat) {
        let endAngle: CGFloat = .pi / 4
        let center = CGPoint(x: bounds.width / 2, y: bounds.height / 2)
        let radius = max(bounds.width, bounds.height)
        
        let path = UIBezierPath(arcCenter: center, radius: radius/2 - arcWidth/2, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        path.lineWidth = arcWidth
        path.lineCapStyle = .round
        color.setStroke()
        path.stroke()
    }
    
    private func drawNeedleCircle() {
        let circleLayer = CAShapeLayer()
        let circlePath = UIBezierPath(arcCenter: CGPoint(x: bounds.width / 2, y: bounds.height / 2), radius: self.bounds.width/20, startAngle: 0.0, endAngle: CGFloat(2 * Double.pi), clockwise: false)
        
        circleLayer.path = circlePath.cgPath
        circleLayer.fillColor = UIColor.black.cgColor
        layer.addSublayer(circleLayer)
    }
    
    private func drawNeedle() -> CAShapeLayer {
        let needlePath = UIBezierPath()
        needlePath.move(to: CGPoint(x: self.bounds.width/2, y: self.bounds.width * 0.95))
        needlePath.addLine(to: CGPoint(x: self.bounds.width * 0.48, y: self.bounds.width * 0.5))
        needlePath.addLine(to: CGPoint(x: self.bounds.width * 0.52, y: self.bounds.width * 0.5))
        needlePath.close()
        
        let triangleLayer = CAShapeLayer()
        triangleLayer.frame = bounds
        triangleLayer.fillColor = UIColor.black.cgColor
        triangleLayer.strokeColor = UIColor.black.cgColor
        triangleLayer.path = needlePath.cgPath
        
        layer.addSublayer(triangleLayer)
        return triangleLayer
    }
    
    func animate(triangleLayer: CAShapeLayer, fromValue: CGFloat, toValue: CGFloat, duration: CFTimeInterval, callBack:@escaping () -> Void) {
        CATransaction.begin()
        let spinAnimation1 = CABasicAnimation(keyPath: "transform.rotation.z")
        spinAnimation1.fromValue = fromValue
        spinAnimation1.toValue = toValue
        spinAnimation1.duration = duration
        spinAnimation1.fillMode = CAMediaTimingFillMode.forwards
        spinAnimation1.isRemovedOnCompletion = false
        
        CATransaction.setCompletionBlock {
            callBack()
        }
        triangleLayer.add(spinAnimation1, forKey: "indeterminateAnimation")
        CATransaction.commit()
    }
}

