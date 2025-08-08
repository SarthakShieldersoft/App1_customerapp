//
//  SFCongratsPopUp.swift
//  Stashfin
//
//  Created by Mac on 27/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

protocol SFCongratsDelegate {
    func knowMoreButtonAction(tag: Int)
}

class SFCongratsPopUp: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel2: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var delegate: SFCongratsDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties(delegate: SFCongratsDelegate? = nil) {
        
        self.tag = 100
        self.delegate = delegate

        let attributedString = NSMutableAttributedString()
        attributedString.attributedText("We are unable to process your loan application based on credit policies", color: .black, font:CustomFont.shared().GETFONT_BOLD(20))
        attributedString.attributedText("\n\nHowever, we have some good news!\nYou are eligible for a virtual card and we encourage you to add funds to the card from your bank account to get exclusive offers.\n", color: .gray, font:CustomFont.shared().GETFONT_SEMI_BOLD(16))
        staticLabel1.attributedText = attributedString

        
        let attributedString1 = NSMutableAttributedString()
        attributedString1.attributedText("the more you ", color: Color.DARK_RED, font:CustomFont.shared().GETFONT_SEMI_BOLD(20))
        attributedString1.attributedText("use,", color: Color.DARK_RED, font:CustomFont.shared().GETFONT_BOLD(20))
        attributedString1.attributedText("\nthe more you ", color: Color.DARK_RED, font:CustomFont.shared().GETFONT_SEMI_BOLD(20))
        attributedString1.attributedText("save!,", color: Color.DARK_RED, font:CustomFont.shared().GETFONT_BOLD(20))
        staticLabel2.attributedText = attributedString1

        buttonView.setProperties(nextBtnTitle: "Know more", delegate: self)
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
        
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
}

extension SFCongratsPopUp: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0
        delegate?.knowMoreButtonAction(tag: self.tag)
    }
}
