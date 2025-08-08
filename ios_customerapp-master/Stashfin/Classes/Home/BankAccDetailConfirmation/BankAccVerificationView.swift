//
//  BankAccVerificationVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 27/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit


protocol BankAccVeriViewDelegate {
    func confirmAction()
}

class BankAccVerificationView : UIView {
    
    private var model = BankAccountVerificationViewModel()
    private var delegate: BankAccVeriViewDelegate?
    private var webPopupView: WebPagePopup!

    @IBOutlet weak var disclamerTextView: NonSelectableLinkTextView!
    @IBOutlet weak var changeAccButton : UIButton!
    @IBOutlet weak var headerimageView: UIImageView!
    @IBOutlet weak var staticLbl1: UILabel!
    @IBOutlet weak var ifscCodeLbl: UILabel!
    @IBOutlet weak var accNumberLbl: UILabel!
    @IBOutlet weak var accLbl: UILabel!
    @IBOutlet weak var bankNameLbl: UILabel!
    @IBOutlet weak var bankLbl: UILabel!
    @IBOutlet weak var ifscLbl: UILabel!
    @IBOutlet weak var changeBankAccountLbl: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var containerView: UIView!
        
    private func setContent() {
        buttonView.setProperties(nextBtnTitle: model.bankAccModel.buttonText, delegate: self)
        
        staticLbl1.text = model.bankAccModel.staticText1
        bankLbl.text = model.bankAccModel.bank
        bankNameLbl.text = model.bankAccModel.bankName
        ifscCodeLbl.text = model.bankAccModel.ifscCode
        ifscLbl.text = model.bankAccModel.ifsc
        accLbl.text = model.bankAccModel.accountNumber
        accNumberLbl.text = model.getAccountNumber()
        changeBankAccountLbl.text = model.bankAccModel.staticText3
        
        changeAccButton.setTitle(model.bankAccModel.changeAccButtonText, for: .normal)
        changeAccButton.setUnderline()
    }
    
    private func setTermsAgreementView(response: [String: Any]) {
        let font = CustomFont.shared().GETFONT_REGULAR(16)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I have read and agree with all terms within the ",
                                                       attributes: [.font: font]))
        
        if let link = response["financing_documents"] as? String, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Financing Documents.",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: " I hereby submit my acceptance to the terms.",
                                                       attributes: [.font: font]))

        disclamerTextView.setProperties(attributedText: fullAttributedString)
        disclamerTextView.delegate = self
    }
    
    func setLayout(width: CGFloat, height: CGFloat, delegate: BankAccVeriViewDelegate? = nil, response: [String: Any]) {
        self.delegate = delegate
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        endEditing(true)
        
        containerView.backgroundColor = .white
        containerView.setCornerRadius(radius: 15)
        
        let boldFont = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        let font = CustomFont.shared().GETFONT_REGULAR(16)
        
        staticLbl1.font = boldFont
        bankNameLbl.font = font
        bankLbl.font = font
        ifscLbl.font = font
        ifscCodeLbl.font = font
        accNumberLbl.font = font
        accLbl.font = font
        changeBankAccountLbl.font = font
        
        accLbl.textColor = Color.DARK_BROWN
        bankLbl.textColor = Color.DARK_BROWN
        ifscLbl.textColor = Color.DARK_BROWN
        
        changeAccButton.setTitleColor(Color.DARK_RED, for: .normal)
        changeAccButton.titleLabel?.font = font
        
        setContent()
        setTermsAgreementView(response: response)

        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_SLIDER_PAGE.rawValue
    }

    func showPopup() {
        self.alpha = 1
        containerView.alpha = 0
        
        self.containerView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.containerView.alpha = 1.0
            self.containerView.frame.origin.y -= 100
        })
    }
    
    @IBAction func didTapOnCloseButton(_ sender: UIButton) {
        CommonHandler.shared().showFloatingButton(hide: true)
        self.alpha = 0.0
        endEditing(true)
    }
    
    @IBAction func didTapOnChangeAccLink(_ sender: UIButton) {
        didTapOnCloseButton(sender)
        
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC, let index = menuVC.getMenuIndex(menuID: menuVC.MENU_PROFILE) {
            menuVC.tableCellTapAction(index: index)
        }
    }
}

//MARK : NextButtonDelegate
extension BankAccVerificationView : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.delegate?.confirmAction()
        self.didTapOnCloseButton(UIButton())
    }
}

extension BankAccVerificationView: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                self.webPopupView = .fromNib()
                self.webPopupView.setLayout(width: CommonHandler.shared().currentNavController.view.frame.size.width, height: CommonHandler.shared().currentNavController.view.frame.size.height)
                CommonHandler.shared().currentNavController.view.addSubview(self.webPopupView)
            }
                        
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }
        
        return false
    }
}
