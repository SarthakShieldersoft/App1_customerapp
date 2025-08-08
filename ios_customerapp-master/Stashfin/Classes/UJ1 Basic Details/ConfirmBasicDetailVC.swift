//
//  ConfirmBasicDetailVC.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ConfirmBasicDetailVC: UIViewController {
    
    @IBOutlet weak var fullNameView: CustomTextFieldView!
    @IBOutlet weak var panNumberView: CustomTextFieldView!
    @IBOutlet weak var dobView: CustomTextFieldView!
    @IBOutlet weak var genderLOV: LOVFieldView!
    @IBOutlet weak var employmentTypeLOV: LOVFieldView!
    @IBOutlet weak var modeOfIncomeLOV: LOVFieldView!
    @IBOutlet weak var monthlyIncomeView: CustomTextFieldView!
    @IBOutlet weak var addressView: UIView!
    @IBOutlet weak var addressHeadingLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var buttonViewHeight: NSLayoutConstraint!
    @IBOutlet weak var infoLabel: UILabel!
    @IBOutlet weak var helpBtnView: NeedHelpButtonView!
    @IBOutlet weak var helpBtnViewHeight: NSLayoutConstraint!

    @IBOutlet weak var addressFieldsHeadingView: UIView!
    @IBOutlet weak var addressFieldHeadingLabel: UILabel!
    @IBOutlet weak var houseNumerView: CustomTextFieldView!
    @IBOutlet weak var addressLine1View: CustomTextFieldView!
    @IBOutlet weak var addressLine2View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var stateLOV: LOVFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var landmarkView: CustomTextFieldView!
    
    private var editButton = UIButton()
    private var selectedLOVDic: [String: DropDown] = [:]
    private var textPopupView: CustomPopupView!
    private let stateArray = StoredData.shared().stateMasterArray.map { $0.copy() as! DropDown }
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    private let TAG_ADDRESS     = 1000
    private let TAG_HOUSE_NO    = 1001
    private let TAG_PINCODE     = 1002
    private let TAG_CITY        = 1003
    private let TAG_STATE       = 1004
    private let TAG_NAME        = 1005
    private let TAG_INCOME      = 1006
    private let TAG_GENDER      = 1008
    private let TAG_EMPLOYMENT  = 1009
    private let TAG_INCOME_MODE = 1010
    
    private var edit_details = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setEditButtonProperties()
        setupView()
        
        Webservices.shared().fetchLoginData { isSuccess in
            if isSuccess {
                self.fillData()
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Confirm Details")
            addEditButton(view: header)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
            editButton.removeFromSuperview()
        }
    }
    
    private func setEditButtonProperties() {
        
        editButton.setTitle("Edit", for: .normal)
        editButton.setImage(UIImage(named: "edit_icon"), for: .normal)
        
        editButton.setTitle("Save", for: .selected)
        editButton.setImage(UIImage(named: "save_icon"), for: .selected)
        
        editButton.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        editButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -15, bottom: 0, right: 0)
        editButton.titleLabel?.textColor = .white
        editButton.layer.masksToBounds = true
        editButton.addTarget(self, action: #selector(editButtonAction), for: .touchUpInside)
    }
    
    private func addEditButton(view: UIView) {
        
        let width = editButton.titleLabel?.text!.widthOfString(usingFont: editButton.titleLabel?.font ?? CustomFont.shared().GETFONT_REGULAR(17))
        editButton.frame = CGRect(x: view.frame.size.width - width! - 50, y: 0, width: width! + 50, height: view.frame.size.height)
        view.addSubview(editButton)
    }
    
    @objc func editButtonAction() {
        if editButton.isSelected {
            // save api
            saveData()
        }
        else {
            editButton.isSelected = !editButton.isSelected
            edit_details = true
            setFieldsInSaveEditMode(editMode: editButton.isSelected)
        }
    }
    
    private func setupView() {
        
        infoLabel.font = CustomFont.shared().GETFONT_REGULAR(14)
        infoLabel.text = "Detail once submitted can not be changed. To check my loan eligibility, I hereby authorize Stashfin to run credit check on my behalf."
        buttonView.setProperties(nextBtnTitle: "Check Your Eligibility", delegate: self)
        self.helpBtnView.setProperties(pageName: .basic_preview)

        addressLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        addressHeadingLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        addressHeadingLabel.textColor = Color.DARK_RED
        addressHeadingLabel.text = "Address"
        
        addressFieldHeadingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        addressFieldHeadingLabel.textColor = Color.DARK_RED
        addressFieldHeadingLabel.text = "Current Address"
        
        
        fullNameView.setProperties(placeHolder: "Full Name", delegate: self, tag: TAG_NAME, showLeftIcon: true, leftIcon: "profile_dark")
        monthlyIncomeView.setProperties(placeHolder: "Monthly Income", type: .Number, delegate: self, tag: TAG_INCOME, showLeftIcon: true, leftIcon: "view_transaction_grey")
        panNumberView.setProperties(placeHolder: "PAN Number", type: .PAN, delegate: self, showLeftIcon: true, showRightIcon: true, leftIcon: "pan_2")
        dobView.setProperties(placeHolder: "Date of Birth", type: .DOB, delegate: self, showLeftIcon: true, showRightIcon: true, leftIcon: "dob_2")
        
        genderLOV.setLOVProperties(lovListTitle: "Gender", tag: TAG_GENDER, delegate: self, optionArray: StoredData.shared().genderDropDownArray(), showLeftIcon: true, leftIcon: "gender")
        employmentTypeLOV.setLOVProperties(lovListTitle: "Employment Type", tag: TAG_EMPLOYMENT, delegate: self, optionArray: StoredData.shared().employmentDropDownArray(), showLeftIcon: true, leftIcon: "designation")
        modeOfIncomeLOV.setLOVProperties(lovListTitle: "Mode of Income", tag: TAG_INCOME_MODE, delegate: self, optionArray: StoredData.shared().modeOfIncomeDropDownArray(), showLeftIcon: true, leftIcon: "total_exp")
        
        houseNumerView.setProperties(placeHolder: "House/Flat No", type: .ADDRESS, delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, showRightIcon: true, leftIcon: "address")
        addressLine1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        addressLine2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        stateLOV.setLOVProperties(lovListTitle: "State", tag: TAG_STATE, delegate: self, optionArray: stateArray, showLeftIcon: true, leftIcon: "city")
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        landmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        
        setFieldsInSaveEditMode()
    }
    
    private func setFieldsInSaveEditMode(editMode: Bool = false) {
        
        addressFieldsHeadingView.isHidden = !editMode
        houseNumerView.isHidden = !editMode
        addressLine1View.isHidden = !editMode
        addressLine2View.isHidden = !editMode
        pincodeView.isHidden = !editMode
        stateLOV.isHidden = !editMode
        cityLOV.isHidden = !editMode
        landmarkView.isHidden = !editMode
        addressView.isHidden = editMode
        buttonViewHeight.constant = editMode ? 0 : 45
        helpBtnViewHeight.constant = (editMode || !self.helpBtnView.showHelpButton()) ? 0 : 50

        if editMode {
            fullNameView.enableTextField()
            monthlyIncomeView.enableTextField()
            panNumberView.enableTextField()
            dobView.enableTextField()
            genderLOV.enableLOV()
            employmentTypeLOV.enableLOV()
            modeOfIncomeLOV.enableLOV()
        }
        else {
            fullNameView.enableTextField(isEnabled: false)
            monthlyIncomeView.enableTextField(isEnabled: false)
            panNumberView.enableTextField(isEnabled: false)
            dobView.enableTextField(isEnabled: false)
            genderLOV.enableLOV(isEnable: false)
            employmentTypeLOV.enableLOV(isEnable: false)
            modeOfIncomeLOV.enableLOV(isEnable: false)
        }
    }
    
    func fillData() {
        
        if let data = StoredData.shared().loginDataModel {
            
            fullNameView.setFieldValue(text: data.customer_name)
            panNumberView.setFieldValue(text: data.pan_number)
            dobView.setFieldValue(text: CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: data.dob))
            houseNumerView.setFieldValue(text: data.house_flat_no)
            modeOfIncomeLOV.autoFillLOVBy(value: data.mode_of_income)
            addressLine1View.setFieldValue(text: data.address_line_1)
            addressLine2View.setFieldValue(text: data.address_line_2)
            pincodeView.setFieldValue(text: data.pin)
            stateLOV.autoFillLOVBy(value: data.state_name)
            cityLOV.autoFillLOVBy(value: data.city_name?.get())
            landmarkView.setFieldValue(text: data.landmark)
            monthlyIncomeView.setFieldValue(text: data.salary)
            genderLOV.autoFillLOVBy(key: data.gender)
            employmentTypeLOV.autoFillLOVBy(value: data.emp_type)
            
            addressLabel.text = "\(CommonUtils.shared().getValidatedString(string: data.house_flat_no)), \(CommonUtils.shared().getValidatedString(string: data.address_line_1)), \(CommonUtils.shared().getValidatedString(string: data.landmark)), \(CommonUtils.shared().getValidatedString(string: data.city_name)), \(CommonUtils.shared().getValidatedString(string: data.state_name)), \(CommonUtils.shared().getValidatedString(string: data.pincode))"
        }
    }
    
    private func saveData() {
        if fullNameView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_NAME)
            return
        }
        else if !panNumberView.getFieldValue().validatePAN {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PAN)
            return
        }
        else if dobView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_DOB)
            return
        }
        else if monthlyIncomeView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.MONTHLY_INCOME)
            return
        }
        else if !houseNumerView.getFieldValue().isEmpty && houseNumerView.getFieldValue().count < 2 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
            return
        }
        else if addressLine1View.getFieldValue().isEmpty {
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
        
        let param: [String: Any] = ["mode"              : "confirm_basic_details",
                                    "edit_details"      : edit_details ? 1 : 0,
                                    "name"              : fullNameView.getFieldValue(),
                                    "pan"               : panNumberView.getFieldValue(),
                                    "dob"               : CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dobView.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE),
                                    "gender"            : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_GENDER)"]?.code),
                                    "emp_type"          : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_EMPLOYMENT)"]?.name),
                                    "mode_of_income"    : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_INCOME_MODE)"]?.name),
                                    "salary"            : monthlyIncomeView.getFieldValue(),
                                    "house_flat_no"     : houseNumerView.getFieldValue(),
                                    "address_line_1"    : addressLine1View.getFieldValue(),
                                    "address_line_2"    : addressLine2View.getFieldValue(),
                                    "pin_code"          : pincodeView.getFieldValue(),
                                    "city"              : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name),
                                    "state"             : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_STATE)"]?.name),
                                    "landmark"          : landmarkView.getFieldValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let status = dictionary["status"] as? String, status.lowercased() == "success" {
                self.editButton.isSelected = !self.editButton.isSelected
                self.setFieldsInSaveEditMode(editMode: self.editButton.isSelected)
                
                Webservices.shared().fetchLoginData { isSuccess in
                    if isSuccess {
                        self.fillData()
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
}

extension ConfirmBasicDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        let param: [String: Any] = ["mode" : "check_eligibility"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            else {
                CommonAlert.shared().showAlert(message: ServiceUrl.ALERT_SERVICE_ERROR)
            }
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
        })
    }
}

extension ConfirmBasicDetailVC: SelectedLOVDelegate {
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

extension ConfirmBasicDetailVC: CustomTFViewDelegate {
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
        else if tag == TAG_INCOME {
            return text.count < Constants.INCOME_LENGTH
        }
        else if tag == TAG_NAME {
            return text.validateName
        }
        
        return true
    }
    
    func addressInfo() {
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView?.setProperties(title: "Address Format", message: StoredData.shared().sampleAddress())
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView.showPopup()
    }
}
