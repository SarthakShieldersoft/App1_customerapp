//
//  GFLoanProtectionPopup.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 18/08/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit

protocol GFLoanProtectionPopupDelegate {
    func getProtectionButtonAction(tag: Int)
}

class GFLoanProtectionPopup: UIView {
    
    @IBOutlet weak var scrollViewHeight: NSLayoutConstraint!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var getLoanProtectionBtn: NextButtonView!
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var titleLbl: UILabel!
    private var webPopupView: WebPagePopup!
    
    private var delegate: GFLoanProtectionPopupDelegate?
    private var insuranceTitle: String?
    private var insuranceDescList: [GFNFinalDisbursalModel.InsuranceDesc]?
    
    
    func setProperties(insuranceTitle: String?, insuranceDescList: [GFNFinalDisbursalModel.InsuranceDesc]?, delegate: GFLoanProtectionPopupDelegate? = nil) {
        self.delegate = delegate
        self.insuranceTitle = insuranceTitle
        self.insuranceDescList = insuranceDescList
        
        getLoanProtectionBtn.setProperties(nextBtnTitle: "Protect Me", delegate: self)
        
        setCellsAndAddToView()
        setDyanmicPopupScroll()
        setDeclarationView()
    }
    
    private func setDyanmicPopupScroll() {
        mainStackView.layoutIfNeeded()
        
        if mainStackView.frame.height > self.frame.height * 0.6 {
            scrollViewHeight.constant = self.frame.height * 0.6
        }
        else {
            scrollViewHeight.constant = mainStackView.frame.height
        }
    }
    
    private func setCellsAndAddToView() {
        titleLbl.text = self.insuranceTitle
        titleLbl.font = CustomFont.shared().GETFONT_MEDIUM(17)
        
        if let insuranceArray = self.insuranceDescList {
            for cells in insuranceArray {
                let obj = CheckMarkCustomView()
                let attributedText = NSMutableAttributedString()
                
                attributedText.append(NSAttributedString(string: "\(cells.title ?? "")", attributes: [.font: CustomFont.shared().GETFONT_MEDIUM(15)]))
                attributedText.append(NSAttributedString(string: "\n\(cells.desc ?? "")", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(13)]))
                
                obj.setPropertiesWithAttributedText(attributedTitle: attributedText, imageUrl: cells.icon)
                mainStackView.addArrangedSubview(obj)
            }
        }
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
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
    
    private func setDeclarationView() {
        let font = CustomFont.shared().GETFONT_REGULAR(13)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "By clicking on \"Protect Me\", I agree to all Product ",
                                                       attributes: [.font: font]))
        
        
        fullAttributedString.append(NSAttributedString(string: "Terms & Conditions",
                                                       attributes:[.link: URL(string: "https://stashfin.com/prepaid_terms_and_conditions")!,
                                                                   .font: font]))
        
        declarationTextView.linkTextAttributes = [.foregroundColor: Color.LIGHT_BLUE]
        declarationTextView.setProperties(attributedText: fullAttributedString)
        declarationTextView.delegate = self
    }
    
    @IBAction func crossBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
}

extension GFLoanProtectionPopup: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.removeFromSuperview()
        delegate?.getProtectionButtonAction(tag: self.tag)
    }
}

extension GFLoanProtectionPopup: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                self.webPopupView = .fromNib()
                self.webPopupView.setLayout(width: AppDelegate.instance.window!.frame.size.width, height: AppDelegate.instance.window!.frame.size.height)
                CommonHandler.shared().homeNavController.view.addSubview(self.webPopupView)
            }
            
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }
        return false
    }
}

