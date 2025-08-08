//
//  CreditShieldInfoPopUp.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol CreditShieldDelegate {
    func getBenefitButtonAction(tag: Int)
}

class CreditShieldInfoPopUp: UIView {
    
    let vModel = CreditShieldViewModel()

    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var checkMarkView1 : CheckMarkCustomView!
    @IBOutlet weak var checkMarkView2 : CheckMarkCustomView!

    private var delegate: CreditShieldDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties(delegate: CreditShieldDelegate? = nil) {
        
        self.tag = 100
        self.delegate = delegate

        staticLabel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        
        staticLabel1.attributedText = NSMutableAttributedString().attributedText(vModel.model.headerText, color: Color.DARK_RED, font: CustomFont.shared().GETFONT_BOLD(24))
        
        checkMarkView1.setPropertiesWithAttributedText(imageName: "cs1_new", attributedTitle: vModel.getText1())

        checkMarkView2.isHidden = true
        
        buttonView.setProperties(nextBtnTitle: vModel.model.buttonTitle, delegate: self)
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

extension CreditShieldInfoPopUp: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.alpha = 0
        delegate?.getBenefitButtonAction(tag: self.tag)
    }
}
