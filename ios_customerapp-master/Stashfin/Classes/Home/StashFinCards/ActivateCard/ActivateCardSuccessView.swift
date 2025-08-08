//
//  ActivateCardSuccessView.swift
//  Stashfin
//
//  Created by Mac Mini on 20/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ActivateCardSuccessView: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var cardType: CardType!

    func setProperties(width: CGFloat, height: CGFloat, cardType: CardType) {
        
        self.cardType = cardType

        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Congratulations!",
                                                          attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        if cardType == .Physical {
            attributedString.append(NSAttributedString(string: "\n\nYou have successfully activated your physical card. You can use your physical card across any online and offline platform by loading your card instantly",
                                                                attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        }
        else {
            attributedString.append(NSAttributedString(string: "\n\nYou have successfully activated your virtual card. You can use your virtual card across any online platform by loading your card instantly",
                                                                attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        }
                
        staticLabel.attributedText = attributedString
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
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
}

extension ActivateCardSuccessView: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0
       
        Webservices.shared().getCardDetailsFromServer(showLoader: true) { isSuccess in
            if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
                menuVC.moveToHomeVC(refreshLOC: true)
            }
        }
    }
}

