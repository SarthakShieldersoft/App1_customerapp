//
//  BasicEmploymentDetailVC.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import SwiftFortuneWheel

class BasicEmploymentDetailVC: UIViewController {
    
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var emailDescLabel: UILabel!
    @IBOutlet weak var panNumberView: CustomTextFieldView!
    @IBOutlet weak var aadhaarNumberView: CustomTextFieldView!
    @IBOutlet weak var aggrementTextView: NonSelectableLinkTextView!
    
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var dobView: CustomTextFieldView!
    @IBOutlet weak var genderLOV: LOVFieldView!
    @IBOutlet weak var employmentTypeLOV: LOVFieldView!
    @IBOutlet weak var armyRankLOV: LOVFieldView!
    @IBOutlet weak var fatherNameRadioView: RadioButtonView!
    @IBOutlet weak var motherNameRadioView: RadioButtonView!
    @IBOutlet weak var nameView: CustomTextFieldView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var salaryBandLOV: LOVFieldView!
    
    private let TAG_GENDER      = 1001
    private let TAG_EMPLOYMENT  = 1002
    private let TAG_NAME        = 1003
    private let TAG_ARMY_RANK   = 1004
    private let TAG_SALARY_BAND = 1005
    private let TAG_PINCODE     = 1006
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private var textPopupView: CustomPopupView!
    
    private var attempt = 0
        
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_PERSONAL_EMAIL.rawValue
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "",showRightMenu: true , showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        titleLbl.text = "Final Step to know\nyour eligibility"
        titleLbl.textColor = Color.DARK_BLUE
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        aadhaarNumberView.isHidden = true
        genderLOV.isHidden = true
        employmentTypeLOV.isHidden = true
        salaryBandLOV.isHidden = true
        armyRankLOV.isHidden = true

        emailView.setProperties(placeHolder: "Personal Email ID", type: .Email, showLeftIcon: true, leftIcon: "mail_2")
//        aadhaarNumberView.setProperties(placeHolder: "Aadhaar Number", type: .AADHAAR, showLeftIcon: true, leftIcon: "residence_icon")
//        emailDescLabel.font = CustomFont.shared().GETFONT_REGULAR(12)
//        emailDescLabel.text = "* For faster approval please verify your Email address"
        
        panNumberView.setProperties(placeHolder: "PAN Number", type: .PAN, showLeftIcon: true, showRightIcon: true, leftIcon: "pan_2")
        pincodeView.setProperties(placeHolder: "PIN Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_code_home")
        dobView.setProperties(placeHolder: "Date of Birth", type: .DOB, showLeftIcon: true, showRightIcon: true, leftIcon: "dob_2")
        salaryBandLOV.setLOVProperties(lovListTitle: "Employee Status", tag: TAG_SALARY_BAND, delegate: self, optionArray: [], showLeftIcon: true, leftIcon: "payemis")
        
//        genderLOV.setLOVProperties(lovListTitle: "Gender", tag: TAG_GENDER, delegate: self, optionArray: StoredData.shared().genderDropDownArray(), showLeftIcon: true, leftIcon: "gender")
//        employmentTypeLOV.setLOVProperties(lovListTitle: "Employment Type", tag: TAG_EMPLOYMENT, delegate: self, optionArray: StoredData.shared().employmentDropDownArray(), showLeftIcon: true, leftIcon: "designation")
     
#if SENTINEL
        pincodeView.isHidden = true

#elseif STASHFIN
        emailView.isHidden = true

        //SA-2171, SA-1743, SA-1042, SA-1706, SA-1189, SA-937
//        if let pan = StoredData.shared().loginDataModel?.pan_number, !pan.isEmpty {
//            panNumberView.isHidden = true
//        }
        
//        if StoredData.shared().loginDataModel?.is_army == true {
//            getArmyRankDropDown()
//            armyRankLOV.setLOVProperties(lovListTitle: "Army Rank", tag: TAG_ARMY_RANK, delegate: self, optionArray:[], showLeftIcon: true, leftIcon: "designation_army")
//        }
//        else {
//            armyRankLOV.isHidden = true
//        }
#endif
        fatherNameRadioView.isHidden = true
        motherNameRadioView.isHidden = true
        nameView.isHidden = true
        
//        fatherNameRadioView.setProperties(title: "Father's Name", delegate: self)
//        motherNameRadioView.setProperties(title: "Mother's Name", delegate: self)
//        nameView.setProperties(placeHolder: "Father's Name (As per PAN Card)", delegate: self, tag: TAG_NAME, showLeftIcon: true, leftIcon: "profile_dark")
//        fatherNameRadioView.radioButton.sendActions(for: .touchUpInside)
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        
//        let font1 = CustomFont.shared().GETFONT_REGULAR(18)
//
//        let fullAttributedString = NSMutableAttributedString()
//
//        fullAttributedString.append(NSAttributedString(string: "Information shared with all Lenders/Lender's agent/Business Correspondent, as the case may be.",
//                                                       attributes: [.font: font1]))
//
        //aggrementTextView.setProperties(attributedText: fullAttributedString)
        aggrementTextView.isHidden = true
        getBasicDetails()
        
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "jour_2_view_basic_details2")
    }
    
    private func getArmyRankDropDown() {
        
        let param: [String: Any] = ["mode" : "army_designation"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: false, allowOfflineAlert: false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let lArray = dictionary["designation"] as? [[String : Any]] {
                
                let array = lArray.map { obj -> DropDown in
                    return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["id"]), name: CommonUtils.shared().getValidatedString(string: obj["designation"]))
                }
                
                self.armyRankLOV.resetLOVWith(list: array)
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func getBasicDetails() {
        let param: [String: Any] = ["mode" : "get_basic_details1"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    if let pan = dictionary["pan"] as? String {
                        self.panNumberView.setFieldValue(text: pan)
                        self.panNumberView.isHidden = true
                    }
                    if let dob = dictionary["dob"] as? String {
                        self.dobView.setFieldValue(text: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dob))
                    }
                    if let listArray = dictionary["salary_band_options"] as? [[String : Any]], !listArray.isEmpty {
                        let array = listArray.map { obj -> DropDown in
                            return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["id"]), name: CommonUtils.shared().getValidatedString(string: obj["title"]))
                        }
                        
                        self.salaryBandLOV.isHidden = false
                        self.salaryBandLOV.resetLOVWith(list: array)
                    }
                    
                }
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"      : "basic_detail_1",
                                    "dob"       : CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dobView.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE),
                                    //"gender"    : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_GENDER)"]?.code),
                                    //"parents"   : fatherNameRadioView.radioButton.isSelected ? "1" : "2"
                                    "attempt"   : attempt
        ]
        
        var metaData: [String : Any] = [:]

        param["pan"] = panNumberView.getFieldValue()
        
        if !self.panNumberView.isHidden {
            metaData["pan_number"] = panNumberView.getCopyPasteFlag()
        }
//        else if let pan = StoredData.shared().loginDataModel?.pan_number, !pan.isEmpty {
//            param["pan"] = pan
//        }
        
#if SENTINEL
        //param ["aadhaar_number"] = aadhaarNumberView.getFieldValue()
        param ["salary_band"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_SALARY_BAND)"]?.name)
        param ["email_id"] = emailView.getFieldValue()

        metaData["email"] = emailView.getCopyPasteFlag()
        
#elseif STASHFIN
        param["pin_code"] = pincodeView.getFieldValue()
        //param ["emp_type"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_EMPLOYMENT)"]?.name)
        //param ["designation"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_ARMY_RANK)"]?.code)
        //param ["mode_of_income"] = ""
#endif
        
//        if fatherNameRadioView.radioButton.isSelected {
//            param["fathers_name"] = nameView.getFieldValue()
//        }
//        else {
//            param["mothers_name"] = nameView.getFieldValue()
//        }
        
        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "jour_2_btn_submit")

                    CommonHandler.shared().navigateToScreen(id: page)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            if let error = error {
                if error == "Dob mismatched" {
                    self.attempt += 1
                    self.verifyDOBPopup(dob: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: self.dobView.getFieldValue()))
                } else {
                    CommonAlert.shared().showAlert(message: error)
                }
            }
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func verifyDOBPopup(dob: String) {
        let dobPopupView: DOBUpdatePopUp = .fromNib()
        dobPopupView.setLayout(width: view.frame.size.width, height: view.frame.size.height)
        dobPopupView.setProperties(date: dob, delegate: self)
        self.view.addSubview(dobPopupView)
        dobPopupView.showPopup()
    }
    
    private func verifyEmailPopup() {
        let htmlStr = "<html><body>You are required to verify the link which has been sent to your official Email ID for faster approval<br><center><strong>\(self.emailView.getFieldValue())<strong></center></body></html>"
        
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView?.setProperties(title: "Verify Your Email", message: htmlStr, delegate: self, showHeaderImage: true, headerImage: "Email", nextButtonTitle: "Confirm")
            self.view.addSubview(self.textPopupView)
        } else {
            self.textPopupView?.setProperties(title: "Verify Your Email", message: htmlStr, delegate: self, showHeaderImage: true, headerImage: "Email", nextButtonTitle: "Confirm")
        }
        self.textPopupView.showPopup()
    }
}

extension BasicEmploymentDetailVC: CustomTFViewDelegate {
    
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_NAME {
            return text.validateName
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        return true
    }
}

extension BasicEmploymentDetailVC: RadioButtonDelegate {
    
    func selectedRadioButton(view: RadioButtonView) {
        
        if !view.radioButton.isSelected {
            view.radioButton.isSelected = true
            
            if view == fatherNameRadioView {
                motherNameRadioView.setButtonState(isSelected: false)
                
                nameView.setFieldTitle(title: "Father's Name (As per PAN Card)")
                nameView.setFieldPlaceHolder(placeHolder: "Father's Name")
            }
            else {
                fatherNameRadioView.setButtonState(isSelected: false)
                
                nameView.setFieldTitle(title: "Mother's Name (As per PAN Card)")
                nameView.setFieldPlaceHolder(placeHolder: "Mother's Name")
            }
        }
    }
}

extension BasicEmploymentDetailVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}

extension BasicEmploymentDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if !panNumberView.isHidden, !panNumberView.getFieldValue().validatePAN {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PAN)
            return
        }
        if !emailView.isHidden, !emailView.getFieldValue().isValidEmail {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return
        }
        if !pincodeView.isHidden, pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
        if !dobView.isHidden, dobView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_DOB)
            return
        }
        if !salaryBandLOV.isHidden, selectedLOVDic["\(TAG_SALARY_BAND)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_BAND)
            return
        }
        
        callSubmitService()
    }
}

extension BasicEmploymentDetailVC: CustomPopupDelegate {
    func actionCallBack(tag: Int) {
        callSubmitService()
    }
}

extension BasicEmploymentDetailVC: DOBUpdatePopUpDelegate {
    func onPressedConfirm(dob: String) {
        dobView.setFieldValue(text: dob)
    }
}
