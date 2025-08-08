//
//  EMIDetailView.swift
//  Stashfin
//
//  Created by Mac on 13/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol EMIDetailViewDelegate {
    func emiChangeAction(updatedAmount: String ,  isFromOverDue : Bool)
    func emiCheckboxAction(updatedAmount: String)
}

class EMIDetailView: UIView {
    
    private var delegate: EMIDetailViewDelegate?
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    
    // row1 view
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var label11: UILabel!
    @IBOutlet weak var label12: UILabel!
    
    // row2 view
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var label21: UILabel!
    @IBOutlet weak var label22: UILabel!
    @IBOutlet weak var infoButtonWidth: NSLayoutConstraint!

    // row3 view
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var label31: UILabel!
    @IBOutlet weak var label32: UILabel!
    @IBOutlet weak var textField32: NoCopyPasteMenuTF!
    
    private var heightConstraint: NSLayoutConstraint!
    private var infoPopupView: FeeDetailsPopupView!
    private var isFromOverDue = false
    private var charges: [String: Any?]!
    var chargeArray = [KeyValueModel]()
    
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("EMIDetailView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(constraints: NSLayoutConstraint, emiDate: String, pAmount: String, interestAmount: String, overDueAmount: String, processingFee: String, charges: [String: Any?], delegate: EMIDetailViewDelegate? = nil) {
        
        self.delegate = delegate
        self.heightConstraint = constraints
        self.charges = charges
        
        bgView.setShadow()
        bgView.setCornerRadius()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = "EMI Amount"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        descriptionLabel.textColor = Color.DARK_RED
        descriptionLabel.text = "EMI Date: \(CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emiDate))"
        
        let emiAmt = getValueForEmiAmt(principalAmt: pAmount, interestAmt: interestAmount, processingFee: processingFee)
        if let emiAmtD  = Double(emiAmt){
            amountLabel.text = "\(emiAmtD)".formatCurrency
        }
        
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        setupEMIViews(line1: pAmount, line2: "Principal Amount", label: label11)
        setupEMIViews(line1: interestAmount, line2: "Interest Amount", label: label12)
        
#if STASHFIN
        setupEMIViews(line1: processingFee, line2: "Platform fees", label: label31)
#elseif SENTINEL
        setupEMIViews(line1: processingFee, line2: "Transaction fees", label: label31)
#endif
        
        label32.font = CustomFont.shared().GETFONT_REGULAR(15)
        label32.text = "Pay EMI(Custom)"
        textField32.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        textField32.text = emiAmt
        textField32.keyboardType = .decimalPad
        textField32.delegate = self
    }
    
    func setPropertiesForOverDueAmount(constraints: NSLayoutConstraint, emiDate: String, overDueAmount: String, processingFee: String, charges: [String: Any?], delegate: EMIDetailViewDelegate? = nil) {
        self.isFromOverDue = true
        self.delegate = delegate
        self.heightConstraint = constraints
        self.charges = charges
        
        bgView.setShadow()
        bgView.setCornerRadius()
        
        let titles = getTitles(overDueAmount: overDueAmount)
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        titleLabel.text = titles.0
        
        let date = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: emiDate)
        
        if !date.isEmpty {
            descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            descriptionLabel.textColor = Color.DARK_RED
            descriptionLabel.text = "Since \(date)"
        }
        
        let latePayment = getLatePaymentCharges()
        
        let overDueAmt = getValueForOverDueAmt(overDueAmt: overDueAmount, latePayment: latePayment, processingFee: processingFee)
        amountLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        amountLabel.text = overDueAmt.formatCurrency
        
        setupEMIViews(line1: overDueAmount, line2: "Overdue EMI", label: label21)
        setupEMIViews(line1: "\(latePayment)", line2: titles.1, label: label22)
        
#if STASHFIN
        setupEMIViews(line1: processingFee, line2: "Platform fees", label: label31)
#elseif SENTINEL
        setupEMIViews(line1: processingFee, line2: "Transaction fees", label: label31)
#endif

        label32.font = CustomFont.shared().GETFONT_REGULAR(15)
        label32.text = titles.2
        textField32.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        textField32.text = overDueAmt
        textField32.keyboardType = .decimalPad
        textField32.delegate = self
        textField32.isEnabled = titles.isEditable
    }

    func getValueForEmiAmt(principalAmt : String? , interestAmt : String? , processingFee : String?)  -> String{
        let principalAmtDouble = Double(principalAmt ?? "0")
        let interestAmtDouble  = Double(interestAmt ?? "0")
        let processingFeeDouble = Double(processingFee ?? "0")
        let amt = (principalAmtDouble ?? 0.0) + (interestAmtDouble ?? 0.0) + (processingFeeDouble ?? 0.0)
        return String(format: "%.2f", amt)
    }
    
    func getValueForOverDueAmt(overDueAmt : String? , latePayment : Double? , processingFee : String?)  -> String{
        let overDueAmtDouble = Double(overDueAmt ?? "0")
        let processingFeeDouble = Double(processingFee ?? "0")
        let amt = (overDueAmtDouble ?? 0.0) + (latePayment ?? 0.0) + (processingFeeDouble ?? 0.0)
        return String(format: "%.2f", amt)
    }

    private func getLatePaymentCharges() -> Double {
        
        var totalAmount = 0.0
        chargeArray.removeAll()
        
        for key in self.charges.keys {
            chargeArray.append(KeyValueModel(field: "\(key) Charge", value: CommonUtils.shared().getValidatedString(string: self.charges[key] ?? "").formatCurrency))
            totalAmount += Double(CommonUtils.shared().getValidatedString(string: self.charges[key] ?? "")) ?? 0.0
        }
        
        chargeArray.append(KeyValueModel(field: "Total Overdue Charges", value: "\(totalAmount)".formatCurrency))

        if totalAmount == 0 || self.charges.count == 1 {
            infoButtonWidth.constant = 0
        }
        
        return totalAmount
    }
    
    private func getTitles(overDueAmount: String) -> (String, String, String, isEditable: Bool) {
         
        var title1 = "Total OverDue"
        var title2 = "Late Payment Charges"
        var title3 = "Pay Overdue(Custom)"
        var isEditable = true
        
        if self.charges.count == 1 {
            if let key = self.charges.keys.first, key.lowercased().contains("credit report") == true {
                title2 = key

                if let overDueAmt = Double(overDueAmount), overDueAmt == 0 {
                    title1 = "Total Fees"
                    title3 = "Total Fees"
                    isEditable = false
                }
            }
        }
        
        return (title1, title2, title3, isEditable: isEditable)
    }
    
    private func setupEMIViews(line1: String, line2: String, label: UILabel) {
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: line1.formatCurrency,
                                                          attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        attributedString.append(NSAttributedString(string: "\n\(line2)",
            attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
        label.attributedText = attributedString
    }
    
    @IBAction func cardButtonClicked(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        heightConstraint.constant = sender.isSelected ? 2*70 + 90 : 90
        
        if isFromOverDue {
            view2.isHidden = !sender.isSelected
            view3.isHidden = !sender.isSelected
        }else{
            view1.isHidden = !sender.isSelected
            view3.isHidden = !sender.isSelected
        }
    }
    
    @IBAction func checkBoxButtonClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
        self.delegate?.emiCheckboxAction(updatedAmount: textField32.text ?? "")
    }
    
    @IBAction func editButtonClicked(_ sender: Any) {
        textField32.becomeFirstResponder()
    }
    
    @IBAction func infoButtonClicked(_ sender: Any) {
        
        if self.infoPopupView == nil {    
            self.infoPopupView = .fromNib()
            
            if let vc = CommonHandler.shared().homeNavController.viewControllers.last {
                self.infoPopupView?.setProperties(width: vc.view.frame.size.width, height: vc.view.frame.size.height, title: "Late Payment Charges", arrList: chargeArray)
                vc.view.addSubview(self.infoPopupView)
            }
        }
        self.infoPopupView.showPopup()
    }
}

extension EMIDetailView: UITextFieldDelegate {
    
    func textFieldDidBeginEditing(_ textField: UITextField) {
        textField.layer.borderColor = Color.DARK_RED.cgColor
    }
    
    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
        textField.layer.borderColor = UIColor.lightGray.cgColor
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField.disableDoubleSpacePeriodIssue(shouldChangeCharactersRange: range, replacementString: string) == false {
            return false
        }
        
        if let text = textField.text, let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange, with: string)
            if (!updatedText.validateAmountString) {
               return false
            }
            else {
                self.delegate?.emiChangeAction(updatedAmount: updatedText, isFromOverDue: isFromOverDue)
            }
        }
        else {
            self.delegate?.emiChangeAction(updatedAmount: textField.text ?? "" , isFromOverDue: isFromOverDue)
        }
        return true
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if let text = textField.text, let value = Double(text) {
            textField.text = String(format: "%.2f", value)
        }
        else {
            textField.text = "0.00"
        }
    }
}
