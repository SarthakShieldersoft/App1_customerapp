//
//  LanguageSelectionPopup.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class LanguageSelectionPopup: UIView {

    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var bgButton: UIButton!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var englishButton: UIButton!
    @IBOutlet weak var hindiButton: UIButton!
    
    func setProperties(width: CGFloat, height: CGFloat) {

        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        staticLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        staticLabel.text = "Choose language / भाषा चुनें"
        
        englishButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        englishButton.setTitle("English", for: .normal)
        
        hindiButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(17)
        hindiButton.setTitle("हिंदी", for: .normal)
        
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.4)
    }
    
    func showPopup() {
         self.alpha = 1
         popupView.alpha = 0
         self.popupView.frame.origin.y += 100
         UIView.animate(withDuration: 0.4, animations: { () -> Void in
             self.popupView.alpha = 1.0
             self.popupView.frame.origin.y -= 100
         })
     }

    @IBAction func closeButtonAction(_ sender: Any) {
        self.alpha = 0
    }
    
    @IBAction func englishButtonAction(_ sender: Any) {
    }
    
    @IBAction func hindiButtonAction(_ sender: Any) {
    }
}
