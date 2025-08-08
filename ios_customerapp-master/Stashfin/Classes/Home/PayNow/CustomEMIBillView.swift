//
//  CustomEMIBillView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 11/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol CustomEMIBillViewDelegate {
    func checkBoxAction(isSelected: Bool, paymentType: PaymentType, editableAmt: Double?, viewObj: CustomEMIBillView)
    func getPayNowEditableAmt(amount: Double, paymentType: PaymentType, viewObj: CustomEMIBillView)
}

enum PaymentType : String {
    case EMIAmount      = "EMI"
    case BillAmount     = "Bill"
    case TotalOverDue   = "Overdue"
    //Exception Payment Types
    case EMIAndOverdue  = "EMI And Overdue"
    case OnlyCharges    = "OnlyCharges"
    case PaymentCode    = "PaymentCode"
}

class CustomEMIBillView: UIView {
    
    @IBOutlet weak var showLessView: UIView!
    @IBOutlet weak var expandStackView: UIStackView!
    @IBOutlet weak var expandedView: UIView!
    @IBOutlet weak var dropDownBtn: UIButton!
    @IBOutlet weak var trailingLbl: UILabel!
    @IBOutlet weak var leadingLbl: UILabel!
    @IBOutlet weak var overdueTopView: UIView!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var checkBoxBtn: UIButton!
    @IBOutlet weak var billEMIView: UIView!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var checkBoxStackView: UIStackView!
    @IBOutlet weak var showLessBtn: UIButton!
    
    private var paymentType: PaymentType!
    private var dropDownTextFieldBtn: UIButton?
    private var radioBtnList = [RadioButtonCardView]()
    private var textFieldEMIObj: PayNowTextFieldCell?
    private var data: PayNowModelClass!
    private var editableAmt: Double?
    
    var payNowDropDownObj: PayNowTextFieldCell?      //there exists only 1 textField in EMI or Overdue, this will be assigned for both cases
    private var dropDownSelectedAmount: Double?              // saving the dropDown in case of dropdown TextFieldType
    private var hasDropDownSetup: Bool = false                                     // if dropdowns havent been set up
    private var delegate: CustomEMIBillViewDelegate?
    
    private let EMI_EXPAND_RADIO_TAG        = 100
    private let EMI_EXPAND_INFO_TAG         = 1000
    private let BILL_EXPAND_TAG             = 10000
    
    private var totalBill: Double = 0
    private var loanIDBillsSet = Set<String>()          //need to set at time of submit
    private var infoPopupView: FeeDetailsPopupView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomEMIBillView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    private func getAttributedText1(type: PaymentType, amount: String) -> NSMutableAttributedString {
        let attributedText = NSMutableAttributedString()
        
        if type == PaymentType.TotalOverDue {
            attributedText.append(NSAttributedString(string: "Total \(type.rawValue)\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16), .foregroundColor: UIColor.darkGray]))
            attributedText.append(NSAttributedString(string: "\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(5)]))
        }else{
            if type == PaymentType.OnlyCharges || type == PaymentType.EMIAndOverdue {
                attributedText.append(NSAttributedString(string: "EMI Amount\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16), .foregroundColor: UIColor.darkGray]))
            } else {
                attributedText.append(NSAttributedString(string: "\(type.rawValue) Amount\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(16), .foregroundColor: UIColor.darkGray]))
            }
            attributedText.append(NSAttributedString(string: "\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(5)]))
        }
        attributedText.append(NSAttributedString(string: amount.formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_BOLD(30), .foregroundColor: Color.DARK_BLUE]))
        
        return attributedText
    }
    
    private func getAttributedText2(date: String) -> NSMutableAttributedString {
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSAttributedString(string: "Due Date\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(13), .foregroundColor: UIColor.darkGray]))
        attributedText.append(NSAttributedString(string:CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: date), attributes: [.font: CustomFont.shared().GETFONT_BOLD(15), .foregroundColor: isDatePassed(dateString: date) ? Color.DARK_RED : UIColor.black]))
        
        return attributedText
        
    }
    
    func setProperties(type: PaymentType = PaymentType.EMIAmount, data: PayNowModelClass, delegate: CustomEMIBillViewDelegate? = nil){
        self.paymentType = type
        self.data = data
        self.delegate = delegate
        
        
        setCardProperties(card: billEMIView)
        setCardProperties(card: expandedView)
        expandedView.isHidden = true
        
        checkBoxBtn.setCheckboxProperties()
        checkBoxBtn.isSelected = true                               // Initially checkbox will always be selected
        
        if type == PaymentType.EMIAndOverdue || type == PaymentType.OnlyCharges {
            topLbl.text = "Your EMI is about to come!"
        } else {
            topLbl.text = "Your \(type.rawValue) is about to come!"
        }
        topLbl.textColor = .darkGray
        topLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        if type == PaymentType.TotalOverDue {
            overdueTopView.isHidden = true
        }
        
        dropDownBtn.setImage(UIImage(named: "downarrow"), for: .normal)
        dropDownBtn.setImage(UIImage(named: "uparrow"), for: .selected)
        dropDownBtn.setTitle("Payment Breakdown ", for: .normal)
        dropDownBtn.semanticContentAttribute = .forceRightToLeft
        dropDownBtn.setUnderline(color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_REGULAR(16))
        
        showLessBtn.setImage(UIImage(named: "uparrow"), for: .normal)
        showLessBtn.setTitle("Show Less ", for: .normal)
        showLessBtn.semanticContentAttribute = .forceRightToLeft
        showLessBtn.setUnderline(color: .black, font: CustomFont.shared().GETFONT_REGULAR(16))
        
        setEMIMainCard()
        
        hideOrShow(hide: true)
    }
    
    func hideCheckBoxBtn(hide: Bool){
        checkBoxBtn.isHidden = hide
    }
    
    private func setEMIMainCard(){
        if paymentType == PaymentType.EMIAmount || paymentType == PaymentType.EMIAndOverdue {
            leadingLbl.attributedText = getAttributedText1(type: paymentType, amount: "\(calculateEMIMainCardAmount())")
            trailingLbl.attributedText = getAttributedText2(date: data.emi_date ?? "")
        }
        else if paymentType == PaymentType.OnlyCharges {
            leadingLbl.attributedText = getAttributedText1(type: paymentType, amount: "\(getSumNewCharges())")
            trailingLbl.attributedText = getAttributedText2(date: data.emi_date ?? "")
        }
        else if paymentType == PaymentType.BillAmount {
            totalBill = calculateBillMainCardAmount()
            leadingLbl.attributedText = getAttributedText1(type: paymentType, amount: "\(totalBill)")
            trailingLbl.attributedText = getAttributedText2(date: data.bill_date ?? "")
        } else if paymentType == PaymentType.TotalOverDue {
            leadingLbl.attributedText = getAttributedText1(type: paymentType, amount: "\(getOverDueMainCardAmt())")
            trailingLbl.attributedText = getAttributedText2(date: data.overdue_emi_date ?? "")
        }
    }
    
    private func setExpandedCustomEMIBillView(){
        hasDropDownSetup = true
        if  paymentType == PaymentType.OnlyCharges{
            setOnlyCharges()
        }
        else if paymentType == PaymentType.EMIAmount || paymentType == PaymentType.EMIAndOverdue{
                setEMIExpandCardProperties()
        }
        else if paymentType == PaymentType.BillAmount {
            setBillExpandCardProperties()
        }
        else if paymentType == PaymentType.TotalOverDue {
            setOverdueExpandCardProperties()
        }
    }
    
    private func setCardProperties(card: UIView){
        card.layer.borderColor = Color.PAY_NOW_BORDER.cgColor
        card.layer.borderWidth = 2
        card.setCornerRadius(radius: 13)
        card.setShadow(radius: 2)
    }
    //On Card Expand Properties Set
    private func setOverdueExpandCardProperties(){
        if expandStackView.arrangedSubviews.isEmpty {
            
            setCommonExpandAmountList(leadingText: "Overdue Amount", trailingText: "\(data.overdue?.get() ?? "")".formatCurrency)

            var totalCharge: Double = 0
            if let charge = data.new_charges {
                for charges in charge {
                    totalCharge += charges.amount ?? 0
                }
            }
            if totalCharge > 0 {
                setCommonExpandAmountList(leadingText: "Charges", trailingText: "\(totalCharge)".formatCurrency, showInfoBtn: true, showSeparator: false)
            } else {
                setCommonExpandAmountList(leadingText: "Charges", trailingText: "\(totalCharge)".formatCurrency, showSeparator: false)
            }
            
            let obj = PayNowTextFieldCell()
            
            obj.setProperties(leadingText: "Total Amount", delegate: self, paymentType: paymentType, data: data)          //if only charges -> its non editable
            self.payNowDropDownObj = obj
            payNowDropDownObj?.setTitleDropDown(amount: getOverDueMainCardAmt(), paymentType: paymentType)
            expandStackView.addArrangedSubview(obj)
            
            hideOrShowRadiobtn(hide: true)
        }
    }
    
    private func setBillExpandCardProperties(){
        if expandStackView.arrangedSubviews.isEmpty {
            let obj1 = PayNowBillViewCell()
            obj1.setHeaderProperties(leadingText: "Date", trailingText: "Amount")
            expandStackView.addArrangedSubview(obj1)
            
            var count = 0
            if let bills = data.bills {
                for bill in bills {
                    let obj = PayNowBillViewCell()
                    obj.setProperties(leadingText: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: bill.date), amount: Double(bill.amount?.get() ?? "") ?? 0, emiAmount: bill.emi_amount ?? 0, showInfoBtn: true, delegate: self, tag: BILL_EXPAND_TAG + count)
                    obj.setLoanID(id: bill.loan_id ?? "")
                    count += 1
                    expandStackView.addArrangedSubview(obj)
                }
            }
            
            if let billCharges = data.bill_charges, billCharges.count > 0 {
                var totalBill: Double = 0
                for charges in billCharges {
                    totalBill += Double(charges.amount?.get() ?? "") ?? 0
                }
                setCommonExpandAmountList(leadingText: "Credit Report Fees", trailingText: "\(totalBill)".formatCurrency)
            }
            
            hideOrShowRadiobtn(hide: true)
        }
    }
    
    private func setEMIExpandCardProperties() {
        if expandStackView.arrangedSubviews.isEmpty {
            var isOverdue = false
            
            if let overdue = data.overdue, Double(overdue.get()) ?? 0 > 0{
                isOverdue = true
            }
            
            if let principalAmount = data.principle {
                setCommonExpandAmountList(leadingText: "Principal Amount", trailingText: "\(principalAmount)".formatCurrency)
            }
            
            if let interest = data.interest {
                setCommonExpandAmountList(leadingText: "Interest", trailingText: "\(interest)".formatCurrency)
            }
            
            var totalCharge: Double = 0
            if let charge = data.new_charges, !isOverdue {
                for charges in charge {
                    totalCharge += charges.amount ?? 0
                }
            }
            if totalCharge > 0 {
                setCommonExpandAmountList(leadingText: "Charges", trailingText: "\(totalCharge)".formatCurrency, showInfoBtn: true, showSeparator: false)
            } else {
                setCommonExpandAmountList(leadingText: "Charges", trailingText: "\(totalCharge)".formatCurrency, showSeparator: false)
            }
            
            let obj = PayNowTextFieldCell()
            obj.setProperties(leadingText: paymentType == PaymentType.EMIAmount ? "Pay Futures EMIs" : "Total Amount", delegate: self, paymentType: paymentType, data: data)
            expandStackView.addArrangedSubview(obj)
            self.payNowDropDownObj = obj
            
            if !isOverdue {
                setEMIDropDownAmount()
            }
            payNowDropDownObj?.setTitleDropDown(amount: calculateEMIMainCardAmount(), paymentType: paymentType)
            
            hideOrShowRadiobtn(hide: true)      // hiding after its created
        }
    }
    
    private func setOnlyCharges() {                         //these views will set when OnlyCharges
        if expandStackView.arrangedSubviews.isEmpty {
            if let principalAmount = data.principle {
                setCommonExpandAmountList(leadingText: "Principal Amount", trailingText: "\(principalAmount)".formatCurrency)
            }
            if let interest = data.interest {
                setCommonExpandAmountList(leadingText: "Interest", trailingText: "\(interest)".formatCurrency)
            }
            setCommonExpandAmountList(leadingText: "Charges", trailingText: "\(getSumNewCharges())".formatCurrency, showInfoBtn: true, showSeparator: false)
            
            let obj = PayNowTextFieldCell()
            obj.setProperties(leadingText: "Total Amount", paymentType: paymentType)                   //need to set Properties is of drop Down
            expandStackView.addArrangedSubview(obj)
            self.payNowDropDownObj = obj
            
            payNowDropDownObj?.setTitleDropDown(amount: getSumNewCharges(), paymentType: paymentType)
        }
    }
    //EMI Utility Func
    
    private func getChargesPopUpList() -> [KeyValueModel] {
        var arr = [KeyValueModel]()
        
        if let newCharges = data.new_charges {
            for charges in newCharges {
                arr.append(KeyValueModel(field: charges.name ?? "", value: "\(charges.amount ?? 0)".formatCurrency))
            }
        }
        
        return arr
    }
    private func calculateEMIMainCardAmount() -> Double {
        if let overdue = data.overdue, Double(overdue.get()) ?? 0 > 0 {
            return data.total_emi_amount ?? 0
        }
        return (data.total_emi_amount ?? 0) + getSumNewCharges()
    }
    
    private func getSumNewCharges() -> Double {
        var newChargesSum: Double = 0
        
        if let newCharges = data.new_charges {
            for charges in newCharges {
                newChargesSum += charges.amount ?? 0
            }
        }
        return newChargesSum
    }

    private func setEMIDropDownAmount(){
        var currentEMI = calculateEMIMainCardAmount()
        dropDownSelectedAmount = currentEMI                 //when expanded selected amnt will be current emi
        
        let currentEMIObj = RadioButtonCardView()
        currentEMIObj.setProperties(text: "Current EMI", tag: EMI_EXPAND_RADIO_TAG, amnt: currentEMI, delegate: self)
        currentEMIObj.radioBtn.isSelected = true            //always current emi will be selected
        radioBtnList.append(currentEMIObj)

        if let futureEmis = data.future_emis {
            var count = 2
            for emis in futureEmis {
                let checkBoxObj = RadioButtonCardView()
                currentEMI += emis.amount ?? 0              //prefix sum of emi
                checkBoxObj.setProperties(text: "Pay next \(count) installments", tag: EMI_EXPAND_RADIO_TAG + count, amnt: currentEMI ,delegate: self)
                count += 1
                radioBtnList.append(checkBoxObj)
            }
        }
        
        for radioObj in radioBtnList {
            checkBoxStackView.addArrangedSubview(radioObj)
        }
    }
    
    //Bill Utility Func
    private func calculateBillMainCardAmount() -> Double {
        var totalBill: Double = 0
        
        if let bill = data.bills {
            for charges in bill {
                totalBill += (Double(charges.amount?.get() ?? "") ?? 0)
                loanIDBillsSet.insert(charges.loan_id ?? "")
            }
        }
        
        if let billCharges = data.bill_charges {
            for charges in billCharges {
                totalBill += Double(charges.amount?.get() ?? "") ?? 0
            }
        }
        
        return totalBill
    }
    
    private func updateBillAmountMainCard(amount: Double, isSelected: Bool, loanID: String){
        if isSelected {
            totalBill += amount
            loanIDBillsSet.insert(loanID)
        }else {
            totalBill -= amount
            loanIDBillsSet.remove(loanID)
        }
        print(loanIDBillsSet)
        leadingLbl.attributedText = getAttributedText1(type: paymentType, amount: "\(totalBill)")
    }
    
    //Overdue Utility func
    
    private func getOverDueMainCardAmt() -> Double {
        if let overdue = data.overdue {
            
            var totalCharge: Double = 0
            if let charge = data.new_charges {
                for charges in charge {
                    totalCharge += charges.amount ?? 0
                }
            }

            return (Double(overdue.get()) ?? 0) + totalCharge
        }
        return 0
    }
    
    //Common Utility Func
    private func setCommonExpandAmountList(leadingText: String, trailingText: String, showInfoBtn: Bool = false, showSeparator: Bool = true){
        let obj = PayNowAmountCell()
        if showInfoBtn {
            obj.setProperties(leadingtext: leadingText, trailingText: trailingText, showSeparator: showSeparator, showInfoBtn: showInfoBtn, infoBtnTag: EMI_EXPAND_INFO_TAG, delegate: self)
        } else {
            obj.setProperties(leadingtext: leadingText, trailingText: trailingText,showSeparator: showSeparator)
        }
        expandStackView.addArrangedSubview(obj)
    }
    
    //Getting Final Amount Func for different Payment Types
    
    func FinalAmount() -> Double {
        if paymentType == PaymentType.TotalOverDue {
            return hasDropDownSetup ? (payNowDropDownObj?.getAmount() ?? 0) : getOverDueMainCardAmt()
        }
        else if paymentType == PaymentType.OnlyCharges {
            return getSumNewCharges()
        }
        else if paymentType == PaymentType.EMIAmount {
            return hasDropDownSetup ? (dropDownSelectedAmount ?? 0) : calculateEMIMainCardAmount()
        }
        else if paymentType == PaymentType.EMIAndOverdue {
            return hasDropDownSetup ? (payNowDropDownObj?.getAmount() ?? 0) : calculateEMIMainCardAmount()
        }
        else if paymentType == PaymentType.BillAmount {
            return hasDropDownSetup ? totalBill : calculateBillMainCardAmount()
        }
        return 0
    }
    
    func getBillLoanIDList() -> Set<String> {
        return loanIDBillsSet
    }
    
    private func isDatePassed(dateString: String) -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if let date = dateFormatter.date(from: dateString) {
            let today = Date()
            return date < today
        } else {
            // Invalid date format
            return false
        }
    }

    private func radioBtnHandler(tag: Int){
        for obj in radioBtnList {
            if tag != obj.getTag() {
                obj.radioBtn.isSelected = false
            }
            else{
                //update the dropdown status
                payNowDropDownObj?.setTitleDropDown(amount: obj.getAmount(), paymentType: paymentType)
                dropDownSelectedAmount = obj.getAmount()
            }
        }
    }
    
    private func hideOrShow(hide: Bool){
        for obj in expandStackView.arrangedSubviews {
            obj.isHidden = hide
        }
        
        showLessView.isHidden = hide
        expandedView.isHidden = hide
    }
    
    private func hideOrShowRadiobtn(hide: Bool){
        for obj in checkBoxStackView.arrangedSubviews {
            obj.isHidden = hide
        }
    }
    
    @IBAction func showLessBtnAction(_ sender: Any) {
        hideOrShow(hide: true)
        hideOrShowRadiobtn(hide: true)
        dropDownTextFieldBtn?.isSelected = false
        dropDownBtn.isSelected = !dropDownBtn.isSelected
    }
    
    @IBAction func dropDownBtnAction(_ sender: Any) {
        if !dropDownBtn.isSelected {
            setExpandedCustomEMIBillView()
            hideOrShow(hide: false)
        } else {    // same as showLess btn action
            hideOrShow(hide: true)
            hideOrShowRadiobtn(hide: true)
            dropDownTextFieldBtn?.isSelected = false
        }
        dropDownBtn.isSelected = !dropDownBtn.isSelected
    }
    @IBAction func checkBoxBtnAction(_ sender: Any) {
        checkBoxBtn.isSelected = !checkBoxBtn.isSelected
        delegate?.checkBoxAction(isSelected: checkBoxBtn.isSelected, paymentType: paymentType, editableAmt: editableAmt, viewObj: self)
    }
}

extension CustomEMIBillView: PayNowTextFieldCellDelegate {
    func dropDownBtn(selected: Bool, button: UIButton) {
        dropDownTextFieldBtn = button
        hideOrShowRadiobtn(hide: !selected)
    }
    
    func getEditableAmount(amount: Double) {
        self.editableAmt = amount
        delegate?.getPayNowEditableAmt(amount: amount, paymentType: paymentType, viewObj: self)
    }
}

extension CustomEMIBillView: RadioButtonCardViewDelegate {
    func radioBtnSelected(tag: Int) {
        radioBtnHandler(tag: tag)                   //tag of button that is is selected
    }
}

extension CustomEMIBillView: PayNowBillViewCellDelegate {
    func onPressInfoBtnAction(tag: Int, emiAmount: Double, sender: UIButton) {
        sender.tooltip("Pay before Bill Date else your amount will be converted into EMIs of \("\(emiAmount)".formatCurrency) due on the \(data.bill_emi_date ?? "") of every month.", orientation: .bottom, configuration: {
            configuration in
            configuration.labelConfiguration.font = CustomFont.shared().GETFONT_REGULAR(13)
            return configuration
        })
    }
    
    func onPressCheckBoxBtnAction(tag: Int, isSelected: Bool, amount: Double, loanID: String) {
        updateBillAmountMainCard(amount: amount, isSelected: isSelected, loanID: loanID)        //updates on main card based on selection
    }
}

extension CustomEMIBillView: PayNowAmountCellDelegate {
    func onPressInfoBtn(tag: Int) {
        if tag == EMI_EXPAND_INFO_TAG {
            if self.infoPopupView == nil {
                self.infoPopupView = .fromNib()
                
                if let vc = CommonHandler.shared().homeNavController.viewControllers.last {
                    self.infoPopupView?.setProperties(width: vc.view.frame.size.width, height: vc.view.frame.size.height, arrList: getChargesPopUpList(), alternateBgColor: .white, addDivider: true)
                    vc.view.addSubview(self.infoPopupView)
                }
            }
            self.infoPopupView.showPopup()
        }
    }
}
