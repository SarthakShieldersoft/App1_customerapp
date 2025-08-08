//
//  PersonalDetailVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PersonalDetailVC: UIViewController {
    
    @IBOutlet weak var validDocumentLOV: LOVFieldView!
    @IBOutlet weak var ovdNumberView: CustomTextFieldView!
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var emailDescLabel: UILabel!
    @IBOutlet weak var maritalStatusLOV: LOVFieldView!
    @IBOutlet weak var residenseTypeLOV: LOVFieldView!
    @IBOutlet weak var occupiedSinceTitleLabel: UILabel!
    @IBOutlet weak var occupiedSinceMonthLOV: LOVFieldView!
    @IBOutlet weak var occupiedSinceYearLOV: LOVFieldView!
    @IBOutlet weak var addressTypeStaticLabel: UILabel!
    @IBOutlet weak var yesButton: UIButton!
    @IBOutlet weak var noButton: UIButton!
    
    // address fields
    @IBOutlet weak var houseNoView: CustomTextFieldView!
    @IBOutlet weak var addressL1View: CustomTextFieldView!
    @IBOutlet weak var addressL2View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var stateLOV: LOVFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var landmarkView: CustomTextFieldView!
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var helpBtnViewHeight: NSLayoutConstraint!

    
    private let TAG_ADDRESS     = 1000
    private let TAG_HOUSE_NO    = 1001
    private let TAG_PINCODE     = 1002
    private let TAG_CITY        = 1003
    private let TAG_OVD         = 1004
    private let TAG_OVD_NUMBER  = 1005
    private let TAG_MSTATUS     = 1006
    private let TAG_RESIDENCE   = 1007
    private let TAG_STATE       = 1008
    private let TAG_MONTH       = 1009
    private let TAG_YEAR        = 1010
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private let stateArray = StoredData.shared().stateMasterArray.map { $0.copy() as! DropDown }
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    private var textPopupView: CustomPopupView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Personal Details", showRightMenu: true, showReferIcon: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
                
        validDocumentLOV.setLOVProperties(lovListTitle: "Officially Valid Document", tag: TAG_OVD, delegate: self, optionArray: StoredData.shared().OVDIDDropDownArray(), showLeftIcon: true, leftIcon: "residence_icon")
        ovdNumberView.isHidden = true
        
        emailView.setProperties(placeHolder: "Email ID", type: .Email, showLeftIcon: true, leftIcon: "mail_2")
        emailDescLabel.font = CustomFont.shared().GETFONT_REGULAR(12)
        emailDescLabel.text = "* For faster approval please verify your Email address"
        
        //From social login if we get email id of that user then save it in local and pre populate on screen where we take personal email id in journey with edit option to change this email id.
        if let email = StoredData.shared().socialLoginModel?.email {
            emailView.setFieldValue(text: email)
        }
        
        maritalStatusLOV.setLOVProperties(lovListTitle: "Marital Status", tag: TAG_MSTATUS, delegate: self, optionArray: StoredData.shared().maritalStatusDropDownArray(), showLeftIcon: true, leftIcon: "marital_status")
        residenseTypeLOV.setLOVProperties(lovListTitle: "Residence Type", tag: TAG_RESIDENCE, delegate: self, optionArray: StoredData.shared().residenceTypeDropDownArray(), showLeftIcon: true, leftIcon: "residence_icon")
        
        occupiedSinceTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        occupiedSinceTitleLabel.text = "Occupied Since (Current Address)"
        occupiedSinceMonthLOV.setLOVProperties(lovListTitle: "Month", tag: TAG_MONTH, delegate: self, optionArray: StoredData.shared().monthDropDownArray(), showLeftIcon: true, leftIcon: "current_address")
        occupiedSinceYearLOV.setLOVProperties(lovListTitle: "Year", tag: TAG_YEAR, delegate: self, optionArray: StoredData.shared().yearDropDownArray(), showLeftIcon: true, leftIcon: "current_address")
        
        addressTypeStaticLabel.text = "Is your permanent address same as the current address?"
        addressTypeStaticLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        yesButton.setTitle("Yes", for: .normal)
        yesButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        noButton.setTitle("No", for: .normal)
        noButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        houseNoView.setProperties(placeHolder: "House/Flat No", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        addressL1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        addressL2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        stateLOV.setLOVProperties(lovListTitle: "State", tag: TAG_STATE, delegate: self, optionArray: stateArray, showLeftIcon: true, leftIcon: "city")
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        landmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        
        self.helpBtnView.setProperties(pageName: .personal)
        helpBtnViewHeight.constant = self.helpBtnView.showHelpButton() ? 50 : 0

        showHideAddressField()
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
    
    private func showHideAddressField(show: Bool = false) {
        refreshFields()
        houseNoView.isHidden = !show
        addressL1View.isHidden = !show
        addressL2View.isHidden = !show
        pincodeView.isHidden = !show
        stateLOV.isHidden = !show
        cityLOV.isHidden = !show
        landmarkView.isHidden = !show
    }
    
    private func refreshFields() {
        houseNoView.setFieldValue()
        addressL1View.setFieldValue()
        addressL2View.setFieldValue()
        pincodeView.setFieldValue()
        stateLOV.resetLOVWith(list: stateArray)
        cityLOV.resetLOVWith(list: cityArray)
        landmarkView.setFieldValue()
    }
    
    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"                      : "personal_details_v2",
                                    "ovd_id"                    : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_OVD)"]?.code),
                                    "ovd_number"                : ovdNumberView.getFieldValue(),
                                    "email_id"                  : emailView.getFieldValue(),
                                    "marital_status"            : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_MSTATUS)"]?.name),
                                    "residence_type"            : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_RESIDENCE)"]?.name),
                                    "occupied_since_month"      : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_MONTH)"]?.name),
                                    "occupied_since_year"       : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_YEAR)"]?.name),
                                    "permanent_address_check"   : landmarkView.getFieldValue()]
        
        if noButton.isSelected {
            param["permanent_address_check"] = 0
            param["permanent_house_flat_no"] = houseNoView.getFieldValue()
            param["permanent_address_line_1"] = addressL1View.getFieldValue()
            param["permanent_address_line_2"] = addressL2View.getFieldValue()
            param["permanent_pin_code"] = pincodeView.getFieldValue()
            param["permanent_city"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name)
            param["permanent_landmark"] = landmarkView.getFieldValue()
        }
        else {
            param["permanent_address_check"] = 1
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func verifyEmailPopup() {
        
        if self.textPopupView == nil {
            let htmlStr = "<html><body>You are required to verify the link which has been sent to your official Email ID for faster approval<br><center><strong>\(self.emailView.getFieldValue())<strong></center></body></html>"

            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView?.setProperties(title: "Verify Your Email", message: htmlStr, delegate: self, showHeaderImage: true, headerImage: "Email", nextButtonTitle: "Confirm")
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView.showPopup()
    }
}

extension PersonalDetailVC: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_ADDRESS {
            return text.isAlphanumericSpecial && text.count <= Constants.ADDRESS_LENGTH
        }
        else if tag == TAG_HOUSE_NO {
            return text.isAlphanumericSpecial && text.count <= Constants.HOUSE_NO_LENGTH
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        else if tag == TAG_OVD_NUMBER {
            if selectedLOVDic["\(TAG_OVD)"]?.code == "1" {
                return text.isNumeric && text.count <= Constants.AADHAR_LENGTH
            }
            else {
                return text.isAlphanumericSpecial && text.count <= 15
            }      
        }
        
        return true
    }
}

extension PersonalDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if selectedLOVDic["\(TAG_OVD)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OVD)
            return
        }
        if ovdNumberView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OVD_NUMBER)
            return
        }
        else if !emailView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return
        }
        else if selectedLOVDic["\(TAG_MSTATUS)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_MSTATUS)
            return
        }
        else if selectedLOVDic["\(TAG_RESIDENCE)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_RESIDENCE_TYPE)
            return
        }
        else if selectedLOVDic["\(TAG_MONTH)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OCCUPIED_SINCE_M)
            return
        }
        else if selectedLOVDic["\(TAG_YEAR)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OCCUPIED_SINCE_Y)
            return
        }
        
        if noButton.isSelected {
            if !houseNoView.getFieldValue().isEmpty && houseNoView.getFieldValue().count < 2 {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
                return
            }
            else if addressL1View.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
                return
            }
            else if pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
                return
            }
            else if selectedLOVDic["\(TAG_STATE)"]?.name == nil {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_STATE)
                return
            }
            else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
                return
            }
            else if landmarkView.getFieldValue().isEmpty {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
                return
            }
            else if landmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
                CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
                return
            }
        }
        else {
            if !yesButton.isSelected {
                CommonAlert.shared().showAlert(message: ToastMessages.SELECT_PERMANENT_ADDRESS)
                return
            }
        }
        
        verifyEmailPopup()
    }
}

extension PersonalDetailVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
        
        if btntag == TAG_STATE {
            if let dd = selectedLOVDic["\(TAG_STATE)"] {
                selectedLOVDic["\(TAG_CITY)"] = nil
                cityLOV.resetLOVWith(parentKey: dd.code, list: cityArray)
            }
        }
        else if btntag == TAG_OVD {
            ovdNumberView.isHidden = false
            ovdNumberView.setFieldValue()
            
            if selectedLOVDic["\(TAG_OVD)"]?.code == "1" {
                ovdNumberView.setProperties(placeHolder: "\(CommonUtils.shared().getValidatedString(string: selectedObj.name)) Number", type: .AADHAAR, delegate: self, tag: TAG_OVD_NUMBER, showLeftIcon: true, showRightIcon: true, leftIcon: "residence_icon")
            }
            else {
                ovdNumberView.setProperties(placeHolder: "\(CommonUtils.shared().getValidatedString(string: selectedObj.name)) Number", delegate: self, tag: TAG_OVD_NUMBER, showLeftIcon: true, leftIcon: "residence_icon")
            }
        }
    }
}

extension PersonalDetailVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        callSubmitService()
    }
}
