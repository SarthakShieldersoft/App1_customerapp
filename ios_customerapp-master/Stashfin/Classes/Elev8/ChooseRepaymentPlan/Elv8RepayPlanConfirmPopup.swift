//
//  Elv8RepayPlanConfirmPopup.swift
//  Stashfin
//
//  Created by Mac on 07/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


protocol RepayPlanConfirmPopupDelegate {
    func confirmCallBack()
}


class Elv8RepayPlanConfirmPopup: UIView {

    struct DataModel {
        let loanAmount: String
        let totalTenure: String
        let approvedAmount: Double
        let totalInterest: Double
        let totalPayableAmount: Double
        let totalFee: Double
    }
    
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var amountTopLabel: UILabel!
    @IBOutlet weak var getStashCashLabel: UILabel!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var declarationTextView: NonSelectableLinkTextView!
    @IBOutlet weak var nextButtonView: NextButtonView!
    @IBOutlet weak var totalAmountView: TotalPayableAmountSubView!
    @IBOutlet weak var emiStackView: UIStackView!
    @IBOutlet weak var emiSubView: EMISubView!

    private var delegate: RepayPlanConfirmPopupDelegate?
    private var model: DataModel!
    private var levelInfo: Elv8ModelClasses.Elv8HomeModel.PlansDetails.LevelInfo!
    private var emiListData: [Elv8ModelClasses.EMIModel]!
    private var webPopupView: WebPagePopup!

    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.removeFromSuperview()
        CommonHandler.shared().showFloatingButton()
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.removeFromSuperview()
        CommonHandler.shared().showFloatingButton()
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.popupView.setCornerRadius(radius: 15)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        self.popupView.alpha = 0
    }

    func showPopup() {
        CommonHandler.shared().showFloatingButton(hide: true)

        self.alpha = 1
        self.popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    func setProperties(model: DataModel, levelInfo: Elv8ModelClasses.Elv8HomeModel.PlansDetails.LevelInfo?, delegate: RepayPlanConfirmPopupDelegate? = nil, emiListData: [Elv8ModelClasses.EMIModel]) {
        
        self.model = model
        self.levelInfo = levelInfo
        self.delegate = delegate
        self.emiListData = emiListData

        updateAmount()
        setPayableAmountView()
        setPayEMIView()
        setStashCashLabel()
        setDeclarationView()
        
        nextButtonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
    }
    
    private func updateAmount() {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: self.model.loanAmount.formatCurrency,
                                                   attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(30)]))

        attributedString.append(NSAttributedString(string: "\n"+"Loan Amount",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
                
        amountTopLabel.attributedText = attributedString
    }
    
    private func setPayableAmountView() {
        totalAmountView.setCornerRadius()
        
        totalAmountView.setData(emiNumber: ("\(self.model.totalTenure) Days", "Tenure"),
                                approvedAmount: ("\(self.model.approvedAmount)".formatCurrency, "Approved Amount"),
                                interest: ("\(self.model.totalInterest)".formatCurrency, "Interest"),
                                fee: ("\(self.model.totalFee)".formatCurrency, "Fee"),
                                amount: ("\(self.model.totalPayableAmount)".formatCurrency, "Payable Amount"),
                                showInfoIcon: false)
    }
    
    private func setPayEMIView() {
        emiStackView.setCornerRadius()
        emiStackView.layer.borderColor = UIColor.lightGray.cgColor
        emiStackView.layer.borderWidth = 1

        emiSubView.setProperties()
        emiSubView.setData(number: "EMI Number", date: "EMI Date", amount: "EMI Amount", textColor: .white, bgColor: Color.DARK_RED, hideDevider: true)
        
        for emiModel in self.emiListData {
            let emiView = EMISubView()
            emiView.setProperties()
            emiView.setData(number: emiModel.number, date: emiModel.date, amount: emiModel.amount)
            emiStackView.addArrangedSubview(emiView)
        }
    }
    
    private func setStashCashLabel() {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "*Please note that your EMI will not be auto-debited from your account. You will be required to repay your loan via our safe and secure payment gateway.",
                                                       attributes: [.font: CustomFont.shared().GETFONT_REGULAR(12)]))
        
        if let amount = self.levelInfo?.cashback_offer_amount, let totalAmount = Int(amount), totalAmount > 0 {
            fullAttributedString.append(NSAttributedString(string: "\n\nHurry! Get \(totalAmount) Stashcash instantly on timely repayment.",
                                                           attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(13)]))
        }
        
        getStashCashLabel.attributedText = fullAttributedString
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
    }
    
    private func setDeclarationView() {
        
        let font = CustomFont.shared().GETFONT_REGULAR(14)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "I have read and agree with all terms within the ",
                                                       attributes: [.font: font]))
        
        if let links = StoredData.shared().elv8DataModel?.agreement_links, let link = links.financing_documents, !link.isEmpty {
            fullAttributedString.append(NSAttributedString(string: "Financing Documents.",
                                                           attributes:[.link: URL(string: link)!,
                                                                       .font: font]))
        }
        
        fullAttributedString.append(NSAttributedString(string: " I hereby submit my acceptance to the terms.",
                                                       attributes: [.font: font]))
        
        declarationTextView.linkTextAttributes = [.foregroundColor: Color.DARK_RED]
        declarationTextView.setProperties(attributedText: fullAttributedString)
        declarationTextView.delegate = self

        checkBoxButton.setCheckboxProperties()
    }
}

extension Elv8RepayPlanConfirmPopup: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if checkBoxButton.isSelected {
            self.alpha = 0
            delegate?.confirmCallBack()
        }
        else {
            CommonAlert.shared().showAlert(message: "Please accept terms and condition")
        }
    }
}

extension Elv8RepayPlanConfirmPopup: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        
        if !URL.absoluteString.isEmpty
        {
            if self.webPopupView == nil
            {
                if let topVC = CommonHandler.shared().homeNavController.topViewController {
                    self.webPopupView = .fromNib()
                    self.webPopupView.setLayout(width: topVC.view.frame.size.width, height: topVC.view.frame.size.height)
                    CommonHandler.shared().currentNavController.view.addSubview(self.webPopupView)
                }
            }
                        
            self.webPopupView.setProperties(url: URL, title: "")
            self.webPopupView.showPopup()
        }

        return false
    }
}
