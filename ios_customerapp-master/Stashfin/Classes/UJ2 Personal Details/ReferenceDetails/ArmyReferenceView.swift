//
//  ArmyReferenceView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 12/07/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
import ContactsUI

class ArmyReferenceView : UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardView: UIView!
    
    @IBOutlet weak var titleLabel: EdgeInsetLabel!
    @IBOutlet weak var nameView: CustomTextFieldView!
    @IBOutlet weak var relationshipLOV: LOVFieldView!
    @IBOutlet weak var mobileView: CustomTextFieldView!
    
    private let TAG_RELATIONSHIP    = 1001
    private var selectedLOVDic: [String: DropDown] = [:]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("ArmyReferenceView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(relationShipArray :[DropDown], title: String, tag: Int) {
//        cardView.setShadow()
//        cardView.setCornerRadius()
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.backgroundColor = Color.DARK_RED
        titleLabel.round(corners: [.topLeft, .topRight], cornerRadius: 15)

        relationshipLOV.setLOVProperties(lovListTitle: "Relation", tag: TAG_RELATIONSHIP, delegate: self, optionArray: relationShipArray, showLeftIcon: true, leftIcon: "relation")

        nameView.setProperties(placeHolder: "Reference Name", type: .Text, delegate: self, showLeftIcon: true, leftIcon: "user_new")
                        
//#if SENTINEL
        mobileView.setProperties(placeHolder: "Contact Number", type: .Mobile, delegate: self, showLeftIcon: true, leftIcon: "reference_phone")
//#else
//        mobileView.setProperties(placeHolder: "Contact Number", type: .PhoneBook, delegate: self, enabled: false, showLeftIcon: true, showRightIcon: true, leftIcon: "reference_phone")
//#endif
    }
    
    func getRelationshipValue() ->  String {
        return CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_RELATIONSHIP)"]?.name)
    }
    
    func validateFieldData() -> Bool {
        
        if selectedLOVDic["\(TAG_RELATIONSHIP)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_RELATIONSHIP)
            return false
        }
        else if nameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_REFERENCE_NAME)
            return false
        }
        else if mobileView.getFieldValue().count != Constants.MOBILE_NUMBER_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_MOBILE_NUMBER)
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

extension ArmyReferenceView: CNContactPickerDelegate {

    func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
        // You can fetch selected name and number in the following way
        var userName = "\(contact.givenName)" //First Name
        
        if !contact.middleName.isEmpty {
            userName.append(" \(contact.middleName)") //Middle Name
        }
        if !contact.familyName.isEmpty {
            userName.append(" \(contact.familyName)") //Last Name
        }
        
        if !userName.isEmpty {
            userName = userName.trimmingCharacters(in: .whitespaces)
            nameView.setFieldValue(text: userName)
        }
        
        // user phone number
        let userPhoneNumbers:[CNLabeledValue<CNPhoneNumber>] = contact.phoneNumbers
        
        if !userPhoneNumbers.isEmpty {
            let firstPhoneNumber:CNPhoneNumber = userPhoneNumbers[0].value
            
            // user phone number string
            let primaryPhoneNumberStr = firstPhoneNumber.stringValue.replacingOccurrences(of: "-", with: "").replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "(", with: "").replacingOccurrences(of: ")", with: "")
            
            //Remove +91, 0 etc. and get last 10 digits only
            mobileView.setFieldValue(text: String(primaryPhoneNumberStr.suffix(10)))
        }
    }
}

extension ArmyReferenceView: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        return true
    }
    
    func openPhoneBook() {
        onClickPickContact()
    }
}

extension ArmyReferenceView: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}

