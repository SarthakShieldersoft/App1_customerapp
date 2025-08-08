//
//  GFCreditShieldPopup.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 28/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation

protocol GFCSPopupDelegate {
    func onClickKnowMore()
}

class GFCreditShieldPopup: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var descTextView: NonSelectableLinkTextView!
    @IBOutlet var bgButton: UIButton!
    private var creditShieldInfoPopUp: CreditShieldInfoPopUp!
    private var webPopupView: WebPagePopup!
    
    private var delegate: GFCSPopupDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        descTextView.font = CustomFont.shared().GETFONT_REGULAR(16)
        popupView.setCornerRadius(radius: 15)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        self.popupView.alpha = 0
    }
    
    func setProperties(delegate: GFCSPopupDelegate? = nil) {
        
        self.delegate = delegate
        
        let font = CustomFont.shared().GETFONT_REGULAR(15)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Credit Shield",
                                                       attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(25), .foregroundColor: Color.DARK_RED]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\nI agree to the ",
                                                       attributes: [.font: font]))
        
        fullAttributedString.append(NSAttributedString(string: "Terms & Conditions ",
                                                       attributes:[.link: URL(string: "https://stashfin.com/prepaid_terms_and_conditions")!,
                                                                   .font: font]))

        fullAttributedString.append(NSAttributedString(string: "to avail the Stash Credit Shield pack.",
                                                       attributes: [.font: font]))
        
        fullAttributedString.append(NSAttributedString(string: "\nKnow More",
                                                       attributes:[.link: URL(string: "knowMore")!,
                                                                   .font: font]))
        descTextView.linkTextAttributes = [.foregroundColor: Color.DARK_RED]
        descTextView.delegate = self
        descTextView.setProperties(attributedText: fullAttributedString)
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
        
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
}

extension GFCreditShieldPopup: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if URL.absoluteString == "knowMore" {
                if self.creditShieldInfoPopUp == nil {
                    self.creditShieldInfoPopUp = .fromNib()
                    self.creditShieldInfoPopUp.setLayout(width: self.frame.size.width, height: self.frame.size.height)
                    self.addSubview(self.creditShieldInfoPopUp)
                }
                self.creditShieldInfoPopUp.setProperties(delegate: self)
                self.creditShieldInfoPopUp.showPopup()
            }
            else {
                if self.webPopupView == nil
                {
                    self.webPopupView = .fromNib()
                    self.webPopupView.setLayout(width: CommonHandler.shared().homeNavController.view.frame.size.width, height: CommonHandler.shared().homeNavController.view.frame.size.height)
                    CommonHandler.shared().homeNavController.view.addSubview(self.webPopupView)
                }
                
                self.webPopupView.setProperties(url: URL, title: "")
                self.webPopupView.showPopup()
            }
        }
        return false

    }
}
extension GFCreditShieldPopup: CreditShieldDelegate {
    func getBenefitButtonAction(tag: Int) {
        delegate?.onClickKnowMore()
    }
}
