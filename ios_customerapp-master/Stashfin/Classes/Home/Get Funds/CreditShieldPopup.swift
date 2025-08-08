//
//  GFCreditShieldPopup.swift
//  StashFin
//
//  Created by ST-MacBookpro on 28/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

protocol CreditShieldPopupKnowMoreDelegate {
    func onClickKnowMore()
}

class GFCreditShieldPopup: UIView {
    
    @IBOutlet weak var knowMoreBtn: UIButton!
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var descTextView: NonSelectableLinkTextView!
    @IBOutlet var bgButton: UIButton!
    
    private var delegate: CreditShieldPopupKnowMoreDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        descTextView.font = CustomFont.shared().GETFONT_REGULAR(16)
        popupView.setCornerRadius(radius: 15)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        self.popupView.alpha = 0
    }

    func setProperties(termsAndConditionLink: String, delegate: CreditShieldPopupKnowMoreDelegate? = nil) {
        
        self.delegate = delegate
        
        let font = CustomFont.shared().GETFONT_REGULAR(17)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Credit Shield",
                                                       attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(25), .foregroundColor: Color.DARK_RED]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nI agree to the ",
                                                       attributes: [.font: font]))

        if !termsAndConditionLink.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Terms & Conditions ",
                                                           attributes:[.link: URL(string: termsAndConditionLink)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: "to avail the Stash Credit Shield pack.",
                                                       attributes: [.font: font]))
        
        descTextView.linkTextAttributes = [.foregroundColor: Color.BLUE]
        descTextView.setProperties(attributedText: fullAttributedString)
        
        knowMoreBtn.setTitle("Know More", for: .normal)
        knowMoreBtn.setTitleColor(Color.DARK_RED, for: .normal)
        knowMoreBtn.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
    }
    
    func showPopup() {
        
        self.alpha = 1
        self.popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
            self.setupTextViewScroll()
        })
    }
    
    private func setupTextViewScroll() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.descTextView.isScrollEnabled = (self.bounds.size.height - 140 > self.popupView.bounds.height)
        }
    }
    
    @IBAction func knowMoreBtnAction(_ sender: Any) {
        self.alpha = 0
        delegate?.onClickKnowMore()
    }
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
}
