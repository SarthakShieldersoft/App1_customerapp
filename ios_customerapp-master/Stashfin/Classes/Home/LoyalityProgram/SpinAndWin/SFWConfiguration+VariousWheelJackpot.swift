//
//  SFWConfiguration+VariousWheelJackpot.swift
//  SwiftFortuneWheelDemoiOS
//
//  Created by Sherzod Khashimov on 7/10/20.
//  Copyright © 2020 Sherzod Khashimov. All rights reserved.
//

import Foundation
import UIKit
import SwiftFortuneWheel

public extension SFWConfiguration {
    static var variousWheelJackpotConfiguration: SFWConfiguration {
        
//        var anchorImage = SFWConfiguration.AnchorImage(imageName: "blueAnchorImage", size: CGSize(width: 6, height: 6), verticalOffset: -10)
//        anchorImage.rotationDegreeOffset = 10
        
        let pin = SFWConfiguration.PinImageViewPreferences(size: CGSize(width: 13, height: 40), position: .top, verticalOffset: -16)
        
        let spin = SFWConfiguration.SpinButtonPreferences(size: CGSize(width: 20, height: 20))
        
        let sliceColorType = SFWConfiguration.ColorType.customPatternColors(colors: nil, defaultColor: .white)
        
        let slicePreferences = SFWConfiguration.SlicePreferences(backgroundColorType: sliceColorType, strokeWidth: 0, strokeColor: .white)
        
        let circlePreferences = SFWConfiguration.CirclePreferences(strokeWidth: 15, strokeColor: .black.withAlphaComponent(0.3))
        
        let wheelPreferences = SFWConfiguration.WheelPreferences(circlePreferences: circlePreferences, slicePreferences: slicePreferences, startPosition: .top)
        
//        wheelPreferences.centerImageAnchor = anchorImage
        
        let configuration = SFWConfiguration(wheelPreferences: wheelPreferences, pinPreferences: pin, spinButtonPreferences: spin)
        
        return configuration
    }
}

public extension TextPreferences {
    static var variousWheelJackpotText: TextPreferences {
        
        let  font =  CustomFont.shared().GETFONT_BOLD(14)
        let  horizontalOffset: CGFloat = 0
        
//        if let customFont = UIFont(name: "ToyBox", size: 20) {
//            font = customFont
//            horizontalOffset = 20
//        }
        
        var textPreferences = TextPreferences(textColorType: SFWConfiguration.ColorType.customPatternColors(colors: nil, defaultColor: .black),
                                              font: font,
                                              verticalOffset: 40)
        
        textPreferences.horizontalOffset = horizontalOffset
        textPreferences.orientation = .horizontal
        textPreferences.alignment = .center
//        textPreferences.isCurved = false
        return textPreferences
    }
}
