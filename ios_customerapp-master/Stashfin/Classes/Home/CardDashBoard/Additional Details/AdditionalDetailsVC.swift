//
//  AdditionalDetailsVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class AdditionalDetailsVC: UIViewController {
    
    
    @IBOutlet weak var permanemtAddressSelectionView: UIView!
    
    @IBOutlet weak var pHouseNoView: CustomTextFieldView!
    @IBOutlet weak var pAddressL1View: CustomTextFieldView!
    @IBOutlet weak var pAddressL2View: CustomTextFieldView!
    @IBOutlet weak var pPincodeView: CustomTextFieldView!
    @IBOutlet weak var pCityLOV: LOVFieldView!
    @IBOutlet weak var pLandmarkView: CustomTextFieldView!
    
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var fathers_name: CustomTextFieldView!
    @IBOutlet weak var pan: CustomTextFieldView!
    @IBOutlet weak var email_id: CustomTextFieldView!
    @IBOutlet weak var gender: LOVFieldView!
    @IBOutlet weak var dob: CustomTextFieldView!
    @IBOutlet weak var houseLine2: CustomTextFieldView!
    @IBOutlet weak var houseLine1: CustomTextFieldView!
    @IBOutlet weak var houseNumber: CustomTextFieldView!
    @IBOutlet weak var city: LOVFieldView!
    @IBOutlet weak var pinCode: CustomTextFieldView!
    
    @IBOutlet weak var yesButton: UIButton!
    @IBOutlet weak var noButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private let TAG_GENDER      = 1000
    private let TAG_NAME        = 1001
    private let TAG_ADDRESS     = 1002
    private let TAG_HOUSE_NO    = 1003
    private let TAG_PINCODE     = 1004
    private let TAG_CITY        = 1004
    private let TAG_P_CITY      = 1005
    private let TAG_SALARY_DATE = 1006
    
    let vModel = AdditionalDetailVM()
    var dModel : AdditionalDetailsModel?
    
    private var selectedLOVDic: [String: DropDown] = [:]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        vModel.dModel = self.dModel
        doInitialConfigurations()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Additional Detail", showBack: true, showMenu: false, showRightMenu: true, showSnoozeOption: true, showReferIcon: true, isFromLoyality: false, showCallButton: false, delegate: nil)
        }
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    
    @IBAction func yesButtonAction(_ sender: UIButton) {
        yesButton.isSelected = true
        noButton.isSelected = false
        showHideAddressField()
    }
    
    @IBAction func noButtonAction(_ sender: UIButton) {
        yesButton.isSelected = false
        noButton.isSelected = true
        showHideAddressField(show: true)
    }
    
    
    private func doInitialConfigurations(){
        fathers_name.isHidden = vModel.getFatherNameIsHidden()
        pan.isHidden = vModel.getPanIsHidden()
        email_id.isHidden = vModel.getIsEmailIsHidden()
        gender.isHidden = vModel.getGenderIsHidden()
        dob.isHidden = vModel.getDOBIsHidden()
        houseNumber.isHidden = vModel.getCurrentAddressIsHidden()
        houseLine1.isHidden = vModel.getCurrentAddressIsHidden()
        houseLine2.isHidden = vModel.getCurrentAddressIsHidden()
        city.isHidden = vModel.getCurrentAddressIsHidden()
        pinCode.isHidden = vModel.getCurrentAddressIsHidden()
        permanemtAddressSelectionView.isHidden = vModel.getCurrentAddressIsHidden()
        showHideAddressField(show: !vModel.getCurrentAddressIsHidden())
        showHideAddressField(show: !vModel.getPermanentAddressIsHidden())
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        mainStackView.isHidden = false
        setData()
    }
    
    
    private func setData() {
        
        fathers_name.setProperties(placeHolder: "Father's Name (As per PAN Card)", delegate: self, tag: TAG_NAME, showLeftIcon: true, leftIcon: "profile_dark")
        pan.setProperties(placeHolder: "PAN (Permanent Account Number)", type: .PAN, showLeftIcon: true, showRightIcon: true, leftIcon: "pan_2")
        email_id.setProperties(placeHolder: "Personal Email ID", type: .Email, showLeftIcon: true, leftIcon: "mail_2")
        gender.setLOVProperties(lovListTitle: "Gender", tag: TAG_GENDER, delegate: self, optionArray: StoredData.shared().genderDropDownArray(), showLeftIcon: true, leftIcon: "gender")
        dob.setProperties(placeHolder: "Date of Birth", type: .DOB, showLeftIcon: true, showRightIcon: true, leftIcon: "dob_2")
        houseNumber.setProperties(placeHolder: "House/Flat No", type: .ADDRESS, delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        houseLine1.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        houseLine2.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pinCode.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        city.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: nil, showLeftIcon: true, leftIcon: "city")
        pHouseNoView.setProperties(placeHolder: "House/Flat No", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        pAddressL1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pAddressL2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pPincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        pCityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_P_CITY, delegate: self, optionArray: nil, showLeftIcon: true, leftIcon: "city")
        pLandmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
    }
    
    private func showHideAddressField(show: Bool = false) {
        refreshFields()
        pHouseNoView.isHidden = !show
        pAddressL1View.isHidden = !show
        pAddressL2View.isHidden = !show
        pPincodeView.isHidden = !show
        pCityLOV.isHidden = !show
        pLandmarkView.isHidden = !show
    }
    
    private func refreshFields(){
        pHouseNoView.setFieldValue()
        pAddressL1View.setFieldValue()
        pAddressL2View.setFieldValue()
        pPincodeView.setFieldValue()
        pCityLOV.resetLOVWith(list: vModel.getCityArray())
        pLandmarkView.setFieldValue()
    }
    
    private func setPostParams() {
        
        vModel.params["mode"] = "virtual_additional_details"
        vModel.params["fathers_name"] = fathers_name.getFieldValue()
        vModel.params["email_id"] = email_id.getFieldValue()
        vModel.params["dob"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dob.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        vModel.params["gender"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_GENDER)"]?.code)
        vModel.params["pan"] = pan.getFieldValue()
        vModel.params["house_flat_no"] = houseNumber.getFieldValue()
        vModel.params["address_line_1"] = houseLine1.getFieldValue()
        vModel.params["address_line_2"] = houseLine2.getFieldValue()
        vModel.params["city"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_CITY)"]?.name)
        vModel.params["pin_code"] = pinCode.getFieldValue()
        
        vModel.params["permanent_address_check"] = 0
        vModel.params["permanent_house_flat_no"] = pHouseNoView.getFieldValue()
        vModel.params["permanent_address_line_1"] = pAddressL1View.getFieldValue()
        vModel.params["permanent_address_line_2"] = pAddressL2View.getFieldValue()
        vModel.params["permanent_pin_code"] = pPincodeView.getFieldValue()
        vModel.params["permanent_city"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_P_CITY)"]?.name)
        vModel.params["permanent_landmark"] = pLandmarkView.getFieldValue()
        vModel.params["card_type"] = "P"
        
        //        if fathers_name.isHidden == false{
        //            vModel.params["fathers_name"] = fathers_name.getFieldValue()
        //        }
        //        if email_id.isHidden == false{
        //            vModel.params["email_id"] = email_id.getFieldValue()
        //        }
        //        if dob.isHidden == false{
        //            vModel.params["dob"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dob.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        //        }
        //        if gender.isHidden == false{
        //            vModel.params["gender"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_GENDER)"]?.code)
        //        }
        //        if pan.isHidden == false{
        //            vModel.params["pan"] = pan.getFieldValue()
        //        }
        //        if houseNumber.isHidden == false {
        //            vModel.params["house_flat_no"] = houseNumber.getFieldValue()
        //        }
        //        if houseLine1.isHidden == false{
        //            vModel.params["address_line_1"] = houseLine1.getFieldValue()
        //        }
        //        if houseLine2.isHidden == false{
        //            vModel.params["address_line_2"] = houseLine2.getFieldValue()
        //        }
        //        if city.isHidden == false{
        //            vModel.params["city"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_CITY)"]?.name)
        //        }
        //        if pinCode.isHidden == false {
        //            vModel.params["pin_code"] = pinCode.getFieldValue()
        //        }
        //
        //        if !vModel.getPermanentAddressIsHidden(){
        //            vModel.params["permanent_address_check"] = 0
        //            vModel.params["permanent_house_flat_no"] = pHouseNoView.getFieldValue()
        //            vModel.params["permanent_address_line_1"] = pAddressL1View.getFieldValue()
        //            vModel.params["permanent_address_line_2"] = pAddressL2View.getFieldValue()
        //            vModel.params["permanent_pin_code"] = pPincodeView.getFieldValue()
        //            vModel.params["permanent_city"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_P_CITY)"]?.name)
        //            vModel.params["permanent_landmark"] = pLandmarkView.getFieldValue()
        //        }
        //
        //        if vModel.getPermanentAddressIsHidden() , !vModel.getCurrentAddressIsHidden() {
        //
        //            if noButton.isSelected {
        //                vModel.params["permanent_address_check"] = 0
        //                vModel.params["permanent_house_flat_no"] = pHouseNoView.getFieldValue()
        //                vModel.params["permanent_address_line_1"] = pAddressL1View.getFieldValue()
        //                vModel.params["permanent_address_line_2"] = pAddressL2View.getFieldValue()
        //                vModel.params["permanent_pin_code"] = pPincodeView.getFieldValue()
        //                vModel.params["permanent_city"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_P_CITY)"]?.name)
        //                vModel.params["permanent_landmark"] = pLandmarkView.getFieldValue()
        //
        //            }else{
        //                vModel.params["permanent_address_check"] = 1
        //            }
        //        }
    }
}

extension AdditionalDetailsVC: CustomTFViewDelegate {
    
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_NAME {
            return text.validateName
        }
        return true
    }
}

extension AdditionalDetailsVC: SelectedLOVDelegate {
    
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}

extension AdditionalDetailsVC : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if fathers_name.isHidden == false , fathers_name.getFieldValue().isEmpty{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_FATHER_NAME)
            return
        }
        if email_id.isHidden == false , !email_id.getFieldValue().isValidEmail{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return
        }
        if gender.isHidden == false , selectedLOVDic["\(TAG_GENDER)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_GENDER)
            return
        }
        if dob.isHidden == false , dob.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_DOB)
            return
        }
        if houseNumber.isHidden == false, !houseNumber.getFieldValue().isEmpty, houseNumber.getFieldValue().count < 2 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
            return
        }
        if houseLine1.isHidden == false , houseLine1.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
            return
        }
        
        if city.isHidden == false , selectedLOVDic["\(TAG_CITY)"]?.name == nil{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
            return
        }
        
        if pinCode.isHidden == false , pinCode.getFieldValue().count < Constants.PIN_CODE_LENGTH{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
        
        
        if vModel.getPermanentAddressIsHidden() ==  false , vModel.getCurrentAddressIsHidden() == true{
            if !pHouseNoView.getFieldValue().isEmpty && pHouseNoView.getFieldValue().count < 2 {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
                return
            }
            else if pAddressL1View.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
                return
            }
            else if pPincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
                return
            }
            else if selectedLOVDic["\(TAG_P_CITY)"]?.name == nil {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
                return
            }
            else if pLandmarkView.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
                return
            }
            else if pLandmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
                return
            }
        }
        
        
        if vModel.getPermanentAddressIsHidden() == false , vModel.getCurrentAddressIsHidden() == false{
            if noButton.isSelected {
                if !pHouseNoView.getFieldValue().isEmpty && pHouseNoView.getFieldValue().count < 2 {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
                    return
                }
                else if pAddressL1View.getFieldValue().isEmpty {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
                    return
                }
                else if pPincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
                    return
                }
                else if selectedLOVDic["\(TAG_P_CITY)"]?.name == nil {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
                    return
                }
                else if pLandmarkView.getFieldValue().isEmpty {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
                    return
                }
                else if pLandmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
                    return
                }
            }
            else
            {
                if !yesButton.isSelected {
                    CommonAlert.shared().showAlert(message: ToastMessages.SELECT_PERMANENT_ADDRESS)
                    return
                }
            }
        }
        setPostParams()
        vModel.callSubmitMissingDetails(showLoader: true, params: vModel.params)
    }
    
}
