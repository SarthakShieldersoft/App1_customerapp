//
//  ProfessionalDetailVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ProfessionalDetailVC: UIViewController {
    
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var companyName: CustomTextFieldView!
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var emailDescLabel: UILabel!
    
    // address fields
    @IBOutlet weak var addressL1View: CustomTextFieldView!
    @IBOutlet weak var addressL2View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var stateLOV: LOVFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var landmarkView: CustomTextFieldView!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var helpBtnViewHeight: NSLayoutConstraint!
    
    
    private let TAG_COMMON          = 1000
    private let TAG_PINCODE         = 1002
    private let TAG_CITY            = 1003
    private let TAG_STATE           = 1004
    
    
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
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_PROFESSIONAL_EMAIL.rawValue
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "", showRightMenu: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        topLbl.text = "By entering your\noccupation details,\nyou may get a higher\ncredit limit"
        topLbl.textColor = Color.DARK_BLUE
        topLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        companyName.setProperties(placeHolder: "Company Name", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "company")
        emailView.setProperties(placeHolder: "Official Email ID", type: .Email, delegate: self, showLeftIcon: true, leftIcon: "mail_2")
        emailDescLabel.font = CustomFont.shared().GETFONT_REGULAR(12)
        emailDescLabel.text = "* You are required to verify the link which has been sent to your official email ID"
        addressL1View.setProperties(placeHolder: "Office Address 1", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "address")
        addressL2View.setProperties(placeHolder: "Office Address 2", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        stateLOV.setLOVProperties(lovListTitle: "State", tag: TAG_STATE, delegate: self, optionArray: stateArray, showLeftIcon: true, leftIcon: "city")
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        
        landmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "landmark_icon")
        
        self.helpBtnView.setProperties(pageName: .professional_salary)
        helpBtnViewHeight.constant = self.helpBtnView.showHelpButton() ? 50 : 0
    }
    
    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"                  : "professional_details_v2",
                                    "company_name"          : companyName.getFieldValue(),
                                    "office_email"          : emailView.getFieldValue(),
                                    "office_address_line_1" : addressL1View.getFieldValue(),
                                    "office_address_line_2" : addressL2View.getFieldValue(),
                                    "office_landmark"       : landmarkView.getFieldValue(),
                                    "office_city"           : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name),
                                    "office_pin"            : pincodeView.getFieldValue(),
                                    "experience"            : 0,
                                    "office_house_flat_no"  : ""]
        
        let metaData: [String : Any] = ["company_name"           : companyName.getCopyPasteFlag(),
                                        "office_email"           : emailView.getCopyPasteFlag(),
                                        "office_address_line_1"  : addressL1View.getCopyPasteFlag(),
                                        "office_address_line_2"  : addressL2View.getCopyPasteFlag(),
                                        "landmark"               : landmarkView.getCopyPasteFlag(),
                                        "pin_code"               : pincodeView.getCopyPasteFlag()]

        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)

        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            //{"message":"Professional information saved successfully.","status":"success","landing_page":"bankstatement_salary","skip":0,"redirect_url":"https:\/\/devapi.stashfin.com\/v2\/api\/siteBankStatement?mode=app","stasheasy_site":"https:\/\/dev.stashfin.com\/"}
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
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
            let htmlStr = "<html><body>You are required to verify the link which has been sent to your Email ID for faster approval<br><center><strong>\(self.emailView.getFieldValue())<strong></center></body></html>"

            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView?.setProperties(title: "Verify Your Email", message: htmlStr, delegate: self, showHeaderImage: true, headerImage: "Email", nextButtonTitle: "Confirm")
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView.showPopup()
    }
}

extension ProfessionalDetailVC: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_COMMON {
            return text.isAlphanumericSpecial && text.count <= Constants.ADDRESS_LENGTH
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        return true
    }
}

extension ProfessionalDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if companyName.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_COMPANY_NAME)
            return
        }
        else if !emailView.getFieldValue().isEmpty && !emailView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return
        }
        else if addressL1View.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OFC_ADDRESS_1)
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
        else if pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
        else if landmarkView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
            return
        }
        
        if !emailView.getFieldValue().isEmpty {
            verifyEmailPopup()
        }
        else {
            callSubmitService()
        }
    }
}

extension ProfessionalDetailVC: SelectedLOVDelegate {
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

extension ProfessionalDetailVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        callSubmitService()
    }
}
