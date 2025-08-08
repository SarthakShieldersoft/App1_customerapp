//
//  ReferenceView.swift
//  Stashfin
//
//  Created by Mac New on 02/11/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import ContactsUI


class ReferenceView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var nameView: CustomTextFieldView!
    @IBOutlet weak var relationshipLOV: LOVFieldView!
    @IBOutlet weak var mobileView: CustomTextFieldView!
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var addressView: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var stateLOV: LOVFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    
    private let TAG_ADDRESS         = 1000
    private let TAG_RELATIONSHIP    = 1001
    private let TAG_PINCODE         = 1002
    private let TAG_CITY            = 1003
    private let TAG_STATE           = 1008
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private let stateArray = StoredData.shared().stateMasterArray.map { $0.copy() as! DropDown }
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    private var heightConstraint: NSLayoutConstraint!

    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("ReferenceView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(constraints: NSLayoutConstraint, title: String, tag: Int) {
        self.heightConstraint = constraints

        cardView.setShadow()
        cardView.setCornerRadius()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        titleLabel.text = title
        titleLabel.textColor = Color.DARK_RED
        
        nameView.setProperties(placeHolder: "Reference Name", type: .Text, delegate: self, showLeftIcon: true, leftIcon: "user_new")
        
        relationshipLOV.setLOVProperties(lovListTitle: "Relationship", tag: TAG_RELATIONSHIP, delegate: self, optionArray: StoredData.shared().relationshipDropDownArray(), showLeftIcon: true, leftIcon: "relation")
        
        mobileView.setProperties(placeHolder: "Mobile Number", type: .PhoneBook, delegate: self, enabled: false, showLeftIcon: true, showRightIcon: true, leftIcon: "reference_phone")
        
        emailView.setProperties(placeHolder: "Email ID", type: .Email, delegate: self, showLeftIcon: true, leftIcon: "mail_2")
        
        addressView.setProperties(placeHolder: "Address", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "office_address")
        
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_code_home")
        
        stateLOV.setLOVProperties(lovListTitle: "State", tag: TAG_STATE, delegate: self, optionArray: stateArray, showLeftIcon: true, leftIcon: "city")
        
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
    }
    
    func getRelationshipValue() ->  String {
        return CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_RELATIONSHIP)"]?.name)
    }
    
    func getCityValue() ->  String {
        return CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name)
    }
    
    func validateFieldData() -> Bool {
        
        if nameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_REFERENCE_NAME)
            return false
        }
        else if selectedLOVDic["\(TAG_RELATIONSHIP)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_RELATIONSHIP)
            return false
        }
        else if mobileView.getFieldValue().count != Constants.MOBILE_NUMBER_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_MOBILE_NUMBER)
            return false
        }
        else if !emailView.getFieldValue().isEmpty && !emailView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return false
        }
        else if addressView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS)
            return false
        }
        else if pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return false
        }
        else if selectedLOVDic["\(TAG_STATE)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_STATE)
            return false
        }
        else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
            return false
        }
        return true
    }
    
    //MARK:- contact picker
    func onClickPickContact(){

        let contactPicker = CNContactPickerViewController()
        contactPicker.delegate = self
        contactPicker.displayedPropertyKeys = [CNContactGivenNameKey, CNContactPhoneNumbersKey]
        CommonHandler.shared().currentNavController.present(contactPicker, animated: true, completion: nil)
    }
}

extension ReferenceView: CNContactPickerDelegate {

    func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
        // You can fetch selected name and number in the following way
        
        // user phone number
        let userPhoneNumbers:[CNLabeledValue<CNPhoneNumber>] = contact.phoneNumbers
        
        if !userPhoneNumbers.isEmpty {
            let firstPhoneNumber:CNPhoneNumber = userPhoneNumbers[0].value
            
            // user phone number string
            let primaryPhoneNumberStr = firstPhoneNumber.stringValue.replacingOccurrences(of: "-", with: "").replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            
            mobileView.setFieldValue(text: primaryPhoneNumberStr)
        }
    }
}

extension ReferenceView: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_ADDRESS {
            return text.isAlphanumericSpecial && text.count <= Constants.ADDRESS_LENGTH
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        
        return true
    }
    
    func openPhoneBook() {
        onClickPickContact()
    }
}

extension ReferenceView: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
        
        if btntag == TAG_STATE {
            if let dd = selectedLOVDic["\(TAG_STATE)"] {
                selectedLOVDic["\(TAG_CITY)"] = nil
                cityLOV.resetLOVWith(parentKey: dd.code, list: cityArray)
            }
        }
    }
}
