//
//  LOVTextFieldView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 18/04/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

@objc protocol LOVTextFieldViewDelegate {
    func dropDownAction(selected: Bool, button: UIButton)
    @objc optional func textFieldEditing(text: String, tag: Int)
}

class LOVTextFieldView: UIView {
    
    @IBOutlet weak var dropDownBtn: UIButton!
    @IBOutlet weak var bgButton: UIButton!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var customView: UIView!
    @IBOutlet var containerVw: UIView!
    
    private var delegate: LOVTextFieldViewDelegate?
    private var paymentType: PaymentType!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("LOVTextFieldView", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(paymentType: PaymentType = PaymentType.EMIAmount, text: String? = nil, delegate: LOVTextFieldViewDelegate? = nil, keyBoardType: UIKeyboardType = .numberPad){
        
        self.paymentType = paymentType
        
        if let nonEditableText = text {
            textField.text = nonEditableText
        }
        if paymentType == PaymentType.EMIAmount {
            textField.textColor = .gray
        }
        textField.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        textField.borderStyle = .none
        
        if paymentType == PaymentType.EMIAmount {
            dropDownBtn.setImage(UIImage(named: "downarrow"), for: .normal)
            dropDownBtn.setImage(UIImage(named: "uparrow"), for: .selected)
        }
        else {
            dropDownBtn.setImage(UIImage(named: "edit_icon")?.withRenderingMode(.alwaysTemplate), for: .normal)
            dropDownBtn.imageView?.tintColor = .black
            textField.keyboardType = keyBoardType
            bgButton.isHidden = true
        }
        
        customView.setMainViewProperties(borderColor: .black)
        customView.setCornerRadius(radius: 5)
        self.delegate = delegate
    }
    
    func setAmountText(text: String){
        textField.text = text
    }
    
    func getTextFieldValue() -> String {
        return textField.text ?? ""
    }
    
    func getAmount() -> Double {
        return Double(textField.text ?? "") ?? 0
    }
    
    @IBAction func dropDownAction(_ sender: Any) {
        textField.becomeFirstResponder()
    }
    
    @IBAction func onPressBgBtn(_ sender: Any) {
        dropDownBtn.isSelected = !dropDownBtn.isSelected
        delegate?.dropDownAction(selected: dropDownBtn.isSelected, button: dropDownBtn)
    }
}


extension LOVTextFieldView: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField.disableDoubleSpacePeriodIssue(shouldChangeCharactersRange: range, replacementString: string) == false {
            return false
        }
        
        var returnValue = true
        
        if let text = textField.text, let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange, with: string)
            
            if !string.isEmpty {
                switch paymentType {
                    
                case .EMIAndOverdue, .TotalOverDue:
                    returnValue = updatedText.validateAmountString && updatedText.count <= 10
                    
                    //SK Change - Todo - not working proper in iOS 16.4
                    if returnValue == true {
                        delegate?.textFieldEditing?(text: updatedText, tag: textField.tag)
                    }
                    
                case .PaymentCode:
                    returnValue = updatedText.count < 10
                    
                default:
                    returnValue = true
                }
            }
            else {
                switch paymentType {
                    
                case .EMIAndOverdue, .TotalOverDue:
                    returnValue = updatedText.validateAmountString || string.isEmpty
                    
                    if returnValue == true {
                        delegate?.textFieldEditing?(text: updatedText, tag: textField.tag)
                    }
                    
                default:
                    returnValue = true
                }
            }
        }
        return returnValue
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {

        if let text = textField.text, paymentType == .EMIAndOverdue || paymentType == .TotalOverDue {
            delegate?.textFieldEditing?(text: text, tag: textField.tag)
        }
    }
}
