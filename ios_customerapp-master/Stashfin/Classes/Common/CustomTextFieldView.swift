//
//  CustomTextFieldView.swift
//  Stashfin
//
//  Created by Mac on 16/12/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit

enum FieldType {
    case Text
    case Mobile
    case PhoneBook
    case Amount
    case AmountNumber
    case Number
    case Decimal
    case Email
    case DOB
    case DATE
    case Password
    case OTP
    case OTP_BANK
    case PIN
    case ADDRESS
    case PAN
    case AADHAAR
    case CARD
    case IFSC
}

@objc protocol CustomTFViewDelegate {
    func validateFields()
    @objc optional func textFieldEditing(text: String, tag: Int) -> Bool
    @objc optional func addressInfo()
    @objc optional func openPhoneBook()
}

class NoCopyPasteMenuTF: UITextField {
    //return false will stop opening of copy paste menu
    open override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(copy(_:)) || action == #selector(paste(_:)) || action == #selector(selectAll(_:)) {
            return self.enableCopyPaste
        }
        else {
            return false
        }
    }
    
    private(set) var isDataPasted = false
    private(set) var enableCopyPaste = true

    func enableCopyPasteFlag(enable: Bool) {
        self.enableCopyPaste = enable
    }
    
    func updateDataPastedFlag(dataPasted: Bool) {
        self.isDataPasted = dataPasted
    }
    
    override func paste(_ sender: Any?) {
        self.isDataPasted = true
        super.paste(sender)
    }
}

class CustomTextFieldView: UIView {
    
    @IBOutlet private var customContainerVw: UIView!
    @IBOutlet weak private var titleLabel: EdgeInsetLabel!
    @IBOutlet weak private var textField: FloatLabelTextField!
    @IBOutlet weak private var currencyLabel: EdgeInsetLabel!
    @IBOutlet weak private var unitLabel: EdgeInsetLabel!
    @IBOutlet weak private var textFieldView: UIView!
    @IBOutlet weak private var rightIconButton: UIButton!
    @IBOutlet weak private var rightIconWidth: NSLayoutConstraint!
    @IBOutlet weak var textFieldTopMargin: NSLayoutConstraint!
    @IBOutlet weak var leftIconHeight: NSLayoutConstraint!
    @IBOutlet weak var leftimageView: UIImageView!
    
    private(set) var textFieldType: FieldType!
    private var isTextPasted = false
    private var delegate: CustomTFViewDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomTextFieldView", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func getCopyPasteFlag() -> Int {
        //1- if copy paste, 2- if typing
        return self.isTextPasted ? 1 : 2
    }
    
    private func addBottomBorderView(){
        textFieldView.addBottomBorderWithColor(color: Color.LIGHT_GRAY , width: 1.0)
    }
    
    func showRightIcon(show:Bool){
        rightIconButton.isHidden = show
    }
    
    func getField() -> NoCopyPasteMenuTF {
        return textField
    }

    func getFieldValue() -> String {
        return textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }
    
    func setFieldValue(text: String? = nil) {
        if let text = text {
            textField.text = text
            
            if textFieldType == .DOB || textFieldType == .DATE {
                if let datePicker = textField.inputView as? UIDatePicker, let preSelectedData = CustomDateFormatter.shared().getRespectiveDateFromString(inputString: text) {
                    datePicker.date = preSelectedData
                }
            }
        }
        else {
            //Reset value
            textField.text = ""
        }
    }
    
    func setFieldPlaceHolder(placeHolder: String) {
        textField.placeholder = placeHolder
    }
    
    func setFieldAttributedPlaceholder(string1: String, string2: String) {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        fullAttributedString.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(12)]))

        textField.attributedPlaceholder = fullAttributedString
    }
    
    private func setFloatingLabel() {
        textField.titleFont = CustomFont.shared().GETFONT_REGULAR(14)
        textField.titleTextColour = .gray
        textField.titleActiveTextColour = Color.DARK_RED
        textField.titleYPadding = 3
    }
    
    func setFieldTitle(title: String) {
        titleLabel.text = title
    }
    
    func setTextFieldFontColor(color : UIColor){
        textField.textColor = color
    }
    
    func hideKeyboard() {
        textField.resignFirstResponder()
    }

    func setBgColorForTextField(color : UIColor){
        self.textField.backgroundColor = color
    }
    
    func setProperties(placeHolder: String = "", title: String = "", type: FieldType? = .Text, delegate: CustomTFViewDelegate? = nil, unitText: String? = "", tag: Int? = 999999, enabled: Bool? = true, minimumDate: Date? = nil, maximumDate: Date? = Date(), removeTopMargin: Bool = false, showLeftIcon: Bool = false, showRightIcon: Bool = false, leftIcon: String = "", setTextFieldViewProperties: Bool = true) {
        
        textFieldType = type
        textFieldView.tag = tag!
        textField.inputView = .none
        textField.isSecureTextEntry = false
        textField.textColor = Color.DARK_BLUE

        self.delegate = delegate
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        setFieldTitle(title: title)

        currencyLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        currencyLabel.text = (type == .Amount || type == .AmountNumber) ? Constants.CURRENCY_SYMBOL : ""
        
        unitLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        unitLabel.text = unitText
        
        if setTextFieldViewProperties {
            textFieldView.setTextFieldViewProperties()
        }
        else {
            addBottomBorderView()
        }
        
        enableTextField(isEnabled: enabled!)
        setFieldPlaceHolder(placeHolder: placeHolder)
        setFloatingLabel()
        
        textFieldTopMargin.constant = removeTopMargin ? 0 : 20
        rightIconWidth.constant = showRightIcon ? 30 : 0
        leftIconHeight.constant = showLeftIcon ? 30 : 0
        
        if showLeftIcon {
            leftimageView.image = UIImage(named: leftIcon)
        }
        
        switch type {
        case .Email:
            textField.keyboardType = .emailAddress
            
        case .Password:
            textField.keyboardType = .default
            textField.isSecureTextEntry = true
            
            //To remove strong password overlay
            if #available(iOS 12, *) {
                textField.textContentType = .oneTimeCode
            }
            else {
                textField.textContentType = .init(rawValue: "")
            }
            
            rightIconButton.setImage(UIImage(named: "eye_close"), for: .normal)
            rightIconButton.setImage(UIImage(named: "eye"), for: .selected)
            
        case .PAN, .IFSC:
            textField.keyboardType = .default
            textField.autocapitalizationType = .allCharacters
            rightIconWidth.constant = 0
            textField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
            
        case .AADHAAR:
            textField.keyboardType = .default
            rightIconWidth.constant = showRightIcon ? 30 : 0
            
            if showRightIcon {
                textField.isSecureTextEntry = true
                
                //To remove strong password overlay
                if #available(iOS 12, *) {
                    textField.textContentType = .oneTimeCode
                }
                else {
                    textField.textContentType = .init(rawValue: "")
                }
                
                rightIconButton.setImage(UIImage(named: "eye_close"), for: .normal)
                rightIconButton.setImage(UIImage(named: "eye"), for: .selected)
            }
            
        case .CARD:
            textField.keyboardType = .default
            //SK Change - VAPT
            rightIconWidth.constant = 0
//            textField.isSecureTextEntry = true
//
//            //To remove strong password overlay
//            if #available(iOS 12, *) {
//                textField.textContentType = .oneTimeCode
//            }
//            else {
//                textField.textContentType = .init(rawValue: "")
//            }
//
//            rightIconButton.setImage(UIImage(named: "eye_close"), for: .normal)
//            rightIconButton.setImage(UIImage(named: "eye"), for: .selected)

        case .OTP, .PIN, .OTP_BANK:
            textField.keyboardType = .phonePad
            textField.isSecureTextEntry = true
            
        case .Mobile:
            textField.keyboardType = .phonePad
            
        case .Number, .AmountNumber:
            textField.keyboardType = .numberPad
            
        case .Decimal, .Amount:
            textField.keyboardType = .decimalPad
            
        case .DOB:
            let maxDate = Calendar.current.date(byAdding: .year, value: -18, to: Date())! //Min Age of 18 years
            
            setInputViewAsDatePicker(minimumDate: getMinDate(), maximumDate: maxDate)
            
        case .DATE:
            if let minDate = minimumDate {
                setInputViewAsDatePicker(minimumDate: minDate, maximumDate: maximumDate)
            }
            else {
                setInputViewAsDatePicker(minimumDate: getMinDate(), maximumDate: maximumDate)
            }
            
        case .ADDRESS:
            textField.keyboardType = .default
            textField.autocapitalizationType = .words
            rightIconButton.setImage(UIImage(named: "info"), for: .normal)
            
        case .PhoneBook:
            textField.keyboardType = .phonePad
            rightIconButton.setImage(UIImage(named: "contact"), for: .normal)

        default:
            textField.keyboardType = .default
            textField.autocapitalizationType = .words
        }
    }
    
    func setKeyboardType(type : UIKeyboardType){
        textField.keyboardType = type
    }
    
    func setCurrencyLabel(){
        currencyLabel.text = Constants.CURRENCY_SYMBOL
    }

    @IBAction func rightIconButtonAction(_ sender: Any) {
        if textFieldType == .ADDRESS {
            delegate?.addressInfo?()
        }
        else if textFieldType == .PhoneBook {
            delegate?.openPhoneBook?()
        }
        else if textFieldType == .DOB || textFieldType == .DATE {
            textField.becomeFirstResponder()
        }
        else if textFieldType == .Password || textFieldType == .PAN || textFieldType == .AADHAAR || textFieldType == .CARD {
            rightIconButton.isSelected = !rightIconButton.isSelected
            textField.isSecureTextEntry = !textField.isSecureTextEntry
        }
    }
    
    private func getMinDate() -> Date? {
        return CustomDateFormatter.shared().getRespectiveDateFromString(inputString: "01-01-1900")
    }
    
    private func setInputViewAsDatePicker(minimumDate: Date?, maximumDate: Date?) {
        
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.date = Date()
        datePicker.minimumDate = minimumDate
        datePicker.maximumDate = maximumDate
        datePicker.addTarget(self, action: #selector(doneButtonClicked), for: .valueChanged)
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        }
        
        //on click of done button set datePicker.date by default in textfield
        textField.addTarget(self, action: #selector(doneButtonClicked), for: .editingDidBegin)
        textField.inputView = datePicker
        textField.clearButtonMode = .never
        
        rightIconButton.setImage(UIImage(named: "occupied_since"), for: .normal)
    }
    
    @objc func doneButtonClicked() {
        
        if let datePicker = textField.inputView as? UIDatePicker {
            //In case user select the dob from datepicker
            updateCopyPasteFlag(string: "", returnValue: true)
            textField.text = datePicker.date.getFormatedDateString(outputFormat: Constants.DATE_FORMAT_VIEW)
        }
    }
    
    func enableTextField(isEnabled: Bool = true) {
        textField.isEnabled = isEnabled
        textField.alpha = isEnabled ? 1.0 : 0.5
        
        textFieldView.setMainViewProperties(borderColor: isEnabled ? Color.DARK_RED : .lightGray)
    }
    
    //Note - last successful action will define whether data is pasted or typed
    private func updateCopyPasteFlag(string: String, returnValue: Bool) {
        if string.count > 1 {
            //When copied data length is more than 1 - check whether this data is pasted or received from scan text feature
            self.isTextPasted = self.textField.isDataPasted && returnValue
        }
        else if string.count == 1 {
            if returnValue {
                //In this case if user type same character which was copied - treat it like pasted if isDataPasted flag is true
                if self.textField.isDataPasted, string == UIPasteboard.general.string {
                    self.isTextPasted = true
                }
                else {
                    self.isTextPasted = false
                }
            }
        }
        else {
            //When last character is deleted
            self.isTextPasted = false
        }
        
        self.textField.updateDataPastedFlag(dataPasted: self.isTextPasted)
    }
}

extension CustomTextFieldView: UITextFieldDelegate {
    
//    func textFieldDidBeginEditing(_ textField: UITextField) {
//        textFieldView.layer.borderColor = Color.DARK_RED.cgColor
//    }
//
//    func textFieldShouldEndEditing(_ textField: UITextField) -> Bool {
//        textFieldView.layer.borderColor = UIColor.lightGray.cgColor
//        return true
//    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if textField.disableDoubleSpacePeriodIssue(shouldChangeCharactersRange: range, replacementString: string) == false {
            return false
        }
        
        var returnValue = true
        
        if let text = textField.text, let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange, with: string)

            //SA-2470
            if !string.isEmpty {
                switch textFieldType {
                case .Email:
                    //Space and contineous dots not allowed in email
                    if string == " " || updatedText.contains("..") { returnValue = false }
                    
                case .Mobile:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.MOBILE_NUMBER_LENGTH
                    
                case .Amount, .AmountNumber:
                    returnValue = updatedText.validateAmountString && (delegate?.textFieldEditing?(text: updatedText, tag: textFieldView.tag) ?? true)
                    
                case .Password:
                    returnValue = updatedText.count <= Constants.PASSWORD_MAX_LENGTH
                    
                case .PAN:
                    returnValue = updatedText.count <= Constants.PAN_LENGTH
                    
                case .AADHAAR:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.AADHAR_LENGTH
                    
                case .CARD:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.CARD_LENGTH
                    
                case .OTP:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.OTP_LENGTH
                    
                case .OTP_BANK:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.BANK_OTP_MAX_LENGTH
                    
                case .PIN:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.PIN_LENGTH
                    
                case .Decimal:
                    returnValue = updatedText.validateAmountString && (delegate?.textFieldEditing?(text: updatedText, tag: textFieldView.tag) ?? true)
                    
                case .Number:
                    returnValue = updatedText.isNumeric && (delegate?.textFieldEditing?(text: updatedText, tag: textFieldView.tag) ?? true)
                    
                case .ADDRESS:
                    returnValue = delegate?.textFieldEditing?(text: updatedText, tag: textFieldView.tag) ?? true
                    
                case .PhoneBook:
                    returnValue = updatedText.isNumeric && updatedText.count <= Constants.MOBILE_NUMBER_LENGTH
                    
                case .Text:
                    returnValue = delegate?.textFieldEditing?(text: updatedText, tag: textFieldView.tag) ?? true
                    
                case .IFSC:
                    returnValue = updatedText.isAlphanumeric && updatedText.count <= 11
                    
                default:
                    returnValue = true
                }
            }
            else {
                switch textFieldType {
                case .Number:
                    //SA-2389
                    returnValue = (updatedText.isNumeric && (delegate?.textFieldEditing?(text: updatedText, tag: textFieldView.tag) ?? true)) || string.isEmpty
                    
                default:
                    returnValue = true
                }
            }
        }
        else {
            returnValue = true
        }
        
        updateCopyPasteFlag(string: string, returnValue: returnValue)

        return returnValue
    }

    @objc func textFieldDidChange(_ textField: UITextField) {
        textField.text = textField.text?.uppercased()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        
        if textFieldType == .Decimal || textFieldType == .Amount {
            if let text = textField.text, let value = Double(text) {
                textField.text = String(format: "%.2f", value)
            }
            else {
                textField.text = "0.00"
            }
        }
        else if textFieldType == .Number || textFieldType == .AmountNumber {
            if let text = textField.text, let value = Int(text), value == 0 {
                textField.text = "0"
            }
        }
        
        if let delegate = self.delegate {
            delegate.validateFields()
        }
    }
}

