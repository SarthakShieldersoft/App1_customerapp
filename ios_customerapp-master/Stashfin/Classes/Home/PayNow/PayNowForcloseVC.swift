//
//  PayNowForcloseVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 01/05/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class PayNowForcloseVC: UIViewController {
    
    @IBOutlet weak var waiverView: PayNowWaiverView!
    @IBOutlet weak var makePaymentBtn: NextButtonView!
    @IBOutlet weak var forecloseCardView: UIView!
    @IBOutlet weak var noDataLabel: UILabel!
    @IBOutlet weak var chargesLbl: UILabel!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var bgScrollView: UIScrollView!
    @IBOutlet weak var overdueTopLbl: UILabel!
    @IBOutlet weak var forcloseAmtLbl: UILabel!
    @IBOutlet weak var totalPayableLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var selectedLoanLbl: UILabel!
    
    private var totalPayableAmt: Double = 0
    private var totalForeclose: Double = 0
    private var totalCharges: Double = 0
    private var waiverAmt: Double = 0
    private var waiverIsSelected = false
    private var numberOfLoans: Int = 0
    
    private var loanIDForecloseSet = Set<String>()
    
    private var data: PayNowModelClass?
    
    override func viewDidLoad() {
        setProperties()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setProperties() {
        totalPayableAmt = getTotalPayableAmt()
        numberOfLoans = loanIDForecloseSet.count
        totalForeclose = getForecloseLoansSum()
        totalCharges = getForecloseCharges()
        
        overdueTopLbl.text = "Pay EMI & Bill today and avoid Charges!"
        overdueTopLbl.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        setCardProperties(card: forecloseCardView)
        
        updateForecloseCard()
        
        let attributedText = NSAttributedString(string: "Selected loans for foreclose", attributes: [.underlineStyle: NSUnderlineStyle.single.rawValue, .font: CustomFont.shared().GETFONT_REGULAR(14)])
        selectedLoanLbl.attributedText = attributedText
        
        if let list = data?.active_loans_list {
            for loans in list {
                let obj = PayNowForecloseLoanCell()
                obj.setProperties(loanID: loans.loan_id ?? "", amount: (Double(loans.amount?.get() ?? "") ?? 0).rounded(), delegate: self)
                mainStackView.addArrangedSubview(obj)
            }
        }
        
        var timerWaiver: Double = 0
        
        if let waiverTimer = data?.waiver_timer, let timer = Double(waiverTimer.get()) {
            timerWaiver = timer
        }
        
        if let waiverAmt = data?.waiver_amount, let waiverAmtDouble = Double(waiverAmt.get()), waiverAmtDouble > 0 {
            waiverView.setProperties(amount: waiverAmtDouble, timer: timerWaiver, delegate: self)
        } else {
            waiverView.isHidden = true
        }
        
        makePaymentBtn.setProperties(nextBtnTitle: "Make Payment", delegate: self)
    }
    
    func setData(data: PayNowModelClass){
        self.data = data
    }
        
    private func getForecloseCharges() -> Double {
        return Double(data?.fore_closure_charges?.get() ?? "") ?? 0
    }
    
    private func getForecloseLoansSum() -> Double {
        var sumOfLoans: Double = 0
        if let list = data?.active_loans_list {
            
            for loans in list {
                loanIDForecloseSet.insert(loans.loan_id ?? "")
                sumOfLoans += (Double(loans.amount?.get() ?? "") ?? 0).rounded()
            }
            return sumOfLoans
        }
        return sumOfLoans
    }
    
    private func getTotalPayableAmt() -> Double {
        return getForecloseCharges() + getForecloseLoansSum()
    }
    
    private func getAttributedText1(amount: String, titleLbl: String,labelFont: UIFont = CustomFont.shared().GETFONT_SEMI_BOLD(16), amountFont: UIFont = CustomFont.shared().GETFONT_BOLD(24)) -> NSMutableAttributedString {
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSAttributedString(string: "\(titleLbl)\n", attributes: [.font: labelFont, .foregroundColor: UIColor.darkGray]))
        attributedText.append(NSAttributedString(string: "\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(5)]))
        attributedText.append(NSAttributedString(string: amount.formatCurrency, attributes: [.font: amountFont, .foregroundColor: Color.DARK_BLUE]))
        
        return attributedText
    }
    
    private func getAttributedText2(date: String) -> NSMutableAttributedString {
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSAttributedString(string: "As on Date\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(14), .foregroundColor: UIColor.darkGray]))
        attributedText.append(NSAttributedString(string:CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: date), attributes: [.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        
        return attributedText
    }
    
    private func setCardProperties(card: UIView){
        card.layer.borderColor = Color.PAY_NOW_BORDER.cgColor
        card.layer.borderWidth = 2
        card.setCornerRadius(radius: 10)
        card.setShadow(radius: 2)
    }
    
    private func updateForecloseCard(){
        totalPayableLbl.attributedText = getAttributedText1(amount: "\(totalPayableAmt)", titleLbl: "Total Payable Amount")
        dateLbl.attributedText = getAttributedText2(date: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data?.date ?? ""))
        
        forcloseAmtLbl.attributedText = getAttributedText1(amount: "\(totalForeclose)", titleLbl: "Foreclose Amount", labelFont: CustomFont.shared().GETFONT_SEMI_BOLD(14), amountFont: CustomFont.shared().GETFONT_BOLD(20))
        chargesLbl.attributedText = getAttributedText1(amount: "\(totalCharges)", titleLbl: "Charges", labelFont: CustomFont.shared().GETFONT_SEMI_BOLD(14), amountFont: CustomFont.shared().GETFONT_BOLD(20))
    }
    
    private func payForcloseService(amount: Double) {
        
        var param: [String: String] = ["mode"           : "payBillEmi",
                                       "amount"         : "\(amount)",
                                       "flag"           : (!waiverView.isHidden && waiverAmt >= 0) ? "27" : "22"]
                
        if !loanIDForecloseSet.isEmpty {
            param["bills"] = loanIDForecloseSet.joined(separator: ",")
        }
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .BILL_EMI)
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }

    private func showMakePaymentPopup(list: [PayMentKeyValueModel], totalPayableAmt: Double) {
        let makePaymentPopupView: PayNowMakePaymentPopup = .fromNib()
        makePaymentPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
        makePaymentPopupView.setProperties(headingText: "Foreclose Payment", list: list, totalPayable: totalPayableAmt, delegate: self)
        self.view.addSubview(makePaymentPopupView)
        makePaymentPopupView.showPopup()
    }
}

extension PayNowForcloseVC:  PayNowForecloseLoanCellDelegate {
    func checkBoxAction(isSelected: Bool, amount: Double, loanID: String) {
        if isSelected {
            totalForeclose += amount
            loanIDForecloseSet.insert(loanID)
        }else {
            totalForeclose -= amount
            loanIDForecloseSet.remove(loanID)
        }
        totalPayableAmt = totalForeclose + totalCharges
        updateForecloseCard()
        waiverView.isHidden = (loanIDForecloseSet.count != numberOfLoans)
    }
}
 
extension PayNowForcloseVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        var finalAmountArray = [PayMentKeyValueModel]()
        
        finalAmountArray.append(PayMentKeyValueModel(key: "Foreclose Amount", value: "\(totalPayableAmt)".formatCurrency, showSeparator: false))
        
        if loanIDForecloseSet.isEmpty {
            CommonAlert.shared().showAlert(message: "Please select at least 1 loan")
            return
        }
        
        if waiverAmt > 0 {
            finalAmountArray.append(PayMentKeyValueModel(key: "Waiver", value: "-\(waiverAmt)".formatCurrency, showSeparator: false))        
        }
        
        let finalAmount = totalPayableAmt - waiverAmt
        
        if finalAmount > 100000 || waiverIsSelected {
            showMakePaymentPopup(list: finalAmountArray, totalPayableAmt: finalAmount)
        }
        else {
            payForcloseService(amount: finalAmount)
        }
    }
}

extension PayNowForcloseVC: PayNowWaiverViewDelegate {
    func checkBoxActionAmnt(isSelected: Bool, amount: Double) {
        waiverIsSelected = isSelected
        waiverAmt = isSelected ? amount : 0
    }
}

extension PayNowForcloseVC: PayNowMakePaymentPopupDelegate {
    func payNowBtnAction(isNeftSelected: Bool) {
        payForcloseService(amount: totalPayableAmt - waiverAmt)
    }
}
