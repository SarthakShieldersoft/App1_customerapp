//
//  BusinessDetailVC.swift
//  Stashfin
//
//  Created by Mac on 23/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class BusinessDetailVC: UIViewController {
    
    @IBOutlet weak var buttonView: NextButtonView!
    
    // address fields
    @IBOutlet weak var officeFlatNoView: CustomTextFieldView!
    @IBOutlet weak var addressL1View: CustomTextFieldView!
    @IBOutlet weak var addressL2View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var stateLOV: LOVFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var landmarkView: CustomTextFieldView!
    
    @IBOutlet weak var businessNameView: CustomTextFieldView!
    @IBOutlet weak var businessSinceLOV: LOVFieldView!
    @IBOutlet weak var typyOfBusinessLOV: LOVFieldView!
    @IBOutlet weak var ownerShipTypeLOV: LOVFieldView!
    
    @IBOutlet weak var sameAsAddressView: UIView!
    @IBOutlet weak var officeAddSameAsLabel: UILabel!
    @IBOutlet weak var sameAsAddYesButton: UIButton!
    @IBOutlet weak var sameAsAddNoButton: UIButton!
    
    @IBOutlet weak var itrGstView: UIView!
    @IBOutlet weak var gstLabel: UILabel!
    @IBOutlet weak var gstYesButton: UIButton!
    @IBOutlet weak var gstNoButton: UIButton!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var helpBtnViewHeight: NSLayoutConstraint!

    
    private let TAG_COMMON          = 1000
    private let TAG_HOUSE_NO        = 1001
    private let TAG_PINCODE         = 1002
    private let TAG_CITY            = 1003
    private let TAG_STATE           = 1004
    private let TAG_BUSINESS_SINCE  = 1007
    private let TAG_BUSINESS_TYPE   = 1008
    private let TAG_OWNERSHIP       = 1009
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private let stateArray = StoredData.shared().stateMasterArray.map { $0.copy() as! DropDown }
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Business Details", showRightMenu: true, showReferIcon: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
        
        self.helpBtnView.setProperties(pageName: .professional_business)
        helpBtnViewHeight.constant = self.helpBtnView.showHelpButton() ? 50 : 0

        officeFlatNoView.setProperties(placeHolder: "Office No.", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        addressL1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "address")
        addressL2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        stateLOV.setLOVProperties(lovListTitle: "State", tag: TAG_STATE, delegate: self, optionArray: stateArray, showLeftIcon: true, leftIcon: "city")
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        
        landmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "landmark_icon")
        
        businessNameView.setProperties(placeHolder: "Registered Business Name", delegate: self, tag: TAG_COMMON, showLeftIcon: true, leftIcon: "company")
                
        businessSinceLOV.setLOVProperties(lovListTitle: "Running Business Since", tag: TAG_BUSINESS_SINCE, delegate: self, optionArray: StoredData.shared().businessSinceDropDownArray(), showLeftIcon: true, leftIcon: "occupied_since")
        
        typyOfBusinessLOV.setLOVProperties(lovListTitle: "Type Of Business", tag: TAG_BUSINESS_TYPE, delegate: self, optionArray: StoredData.shared().typeOfBusinessDropDownArray(), showLeftIcon: true, leftIcon: "business_type")
        ownerShipTypeLOV.setLOVProperties(lovListTitle: "Ownership Type", tag: TAG_OWNERSHIP, delegate: self, optionArray: StoredData.shared().ownerTypeDropDownArray(), showLeftIcon: true, leftIcon: "home_bold")
        
        officeAddSameAsLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        officeAddSameAsLabel.text = "Is your Office Address same as your Home Address"
        
        //Hide ITR/GST
        itrGstView.isHidden = true
        gstLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        gstLabel.text = "GST"
        
        showHideAddressFields()
    }
    
    private func showHideAddressFields(show: Bool = false) {
        refreshFields()
        officeFlatNoView.isHidden = !show
        addressL1View.isHidden = !show
        addressL2View.isHidden = !show
        pincodeView.isHidden = !show
        stateLOV.isHidden = !show
        cityLOV.isHidden = !show
        landmarkView.isHidden = !show
    }
    
    private func refreshFields() {
        officeFlatNoView.setFieldValue()
        addressL1View.setFieldValue()
        addressL2View.setFieldValue()
        pincodeView.setFieldValue()
        stateLOV.resetLOVWith(list: stateArray)
        cityLOV.resetLOVWith(list: cityArray)
        landmarkView.setFieldValue()
    }
    
    @IBAction func sameAsAddYesButtonAction(_ sender: Any) {
        sameAsAddNoButton.isSelected = false
        sameAsAddYesButton.isSelected = true
        showHideAddressFields()
    }
    
    @IBAction func sameAsAddNoButton(_ sender: Any) {
        sameAsAddNoButton.isSelected = true
        sameAsAddYesButton.isSelected = false
        showHideAddressFields(show: true)
    }
    
    @IBAction func gstYesButtonAction(_ sender: Any) {
        gstYesButton.isSelected = true
        gstNoButton.isSelected = false
    }
    
    @IBAction func gstNoButtonAction(_ sender: Any) {
        gstYesButton.isSelected = false
        gstNoButton.isSelected = true
    }
    
    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"              : "business_details",
                                    "business_name"     : businessNameView.getFieldValue(),
                                    "working_since"     : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_BUSINESS_SINCE)"]?.name),
                                    "business_type"     : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_BUSINESS_TYPE)"]?.name),
                                    "ownership_type"    : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_OWNERSHIP)"]?.name),
                                    "gst_flag"          : 0]
        
        var metaData: [String : Any] = ["business_name" : businessNameView.getCopyPasteFlag()]

        if sameAsAddNoButton.isSelected {
            param["offc_home_flag"]         = 0
            param["office_house_flat_no"]   = officeFlatNoView.getFieldValue()
            param["office_address_line_1"]  = addressL1View.getFieldValue()
            param["office_address_line_2"]  = addressL2View.getFieldValue()
            param["pincode"]                = pincodeView.getFieldValue()
            param["city_name"]              = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name)
            param["landmark"]               = landmarkView.getFieldValue()
            
            metaData["office_address"]          = officeFlatNoView.getCopyPasteFlag()
            metaData["office_address_line_1"]   = addressL1View.getCopyPasteFlag()
            metaData["office_address_line_2"]   = addressL2View.getCopyPasteFlag()
            metaData["pin_code_business"]       = pincodeView.getCopyPasteFlag()
            metaData["business_landmark"]       = landmarkView.getCopyPasteFlag()
        }
        else {
            param["offc_home_flag"] = 1
        }
        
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
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension BusinessDetailVC: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_COMMON {
            return text.isAlphanumericSpecial && text.count <= Constants.ADDRESS_LENGTH
        }
        else if tag == TAG_HOUSE_NO {
            return text.isAlphanumericSpecial && text.count <= Constants.HOUSE_NO_LENGTH
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        return true
    }
}

extension BusinessDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if businessNameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_BUSINESS_NAME)
            return
        }
        else if selectedLOVDic["\(TAG_BUSINESS_SINCE)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_BUSINESS_SINCE)
            return
        }
        else if selectedLOVDic["\(TAG_BUSINESS_TYPE)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_BUSINESS_TYPE)
            return
        }
        else if selectedLOVDic["\(TAG_OWNERSHIP)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OWNER_TYPE)
            return
        }
        else if sameAsAddNoButton.isSelected == false && sameAsAddYesButton.isSelected == false {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_CHECK)
            return
        }
        else if sameAsAddNoButton.isSelected {
            
            if !officeFlatNoView.getFieldValue().isEmpty && officeFlatNoView.getFieldValue().count < 2 {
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
        }
//        else if gstYesButton.isSelected == false && gstNoButton.isSelected == false {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_GST)
//            return
//        }
        
        callSubmitService()
    }
}

extension BusinessDetailVC: SelectedLOVDelegate {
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
