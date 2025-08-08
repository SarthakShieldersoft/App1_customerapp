//
//  MissingDetailsVC.swift
//  Stashfin
//
//  Created by Mac on 05/12/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class MissingDetailsVC: UIViewController {
    
    @IBOutlet weak var cTopLbl: UILabel!
    @IBOutlet weak var pTopLbl: UILabel!
    @IBOutlet weak var topLbl: UILabel!
    @IBOutlet weak var permanemtAddressSelectionView: UIView!
    
    @IBOutlet weak var employmentTypeLOV: LOVFieldView!
    @IBOutlet weak var monthlyIncomeView: CustomTextFieldView!
    @IBOutlet weak var pHouseNoView: CustomTextFieldView!
    @IBOutlet weak var pAddressL1View: CustomTextFieldView!
    @IBOutlet weak var pAddressL2View: CustomTextFieldView!
    @IBOutlet weak var pPincodeView: CustomTextFieldView!
    @IBOutlet weak var pCityLOV: LOVFieldView!
    @IBOutlet weak var pLandmarkView: CustomTextFieldView!
    @IBOutlet weak var salaryDate: LOVFieldView!
    @IBOutlet weak var companyName: CustomTextFieldView!
    
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var fathers_name: CustomTextFieldView!
    @IBOutlet weak var pan: CustomTextFieldView!
    @IBOutlet weak var email_id: CustomTextFieldView!
    @IBOutlet weak var aadhaarNumber: CustomTextFieldView!
    @IBOutlet weak var gender: LOVFieldView!
    @IBOutlet weak var dob: CustomTextFieldView!
    @IBOutlet weak var houseLine2: CustomTextFieldView!
    @IBOutlet weak var houseLine1: CustomTextFieldView!
    @IBOutlet weak var houseNumber: CustomTextFieldView!
    @IBOutlet weak var city: LOVFieldView!
    @IBOutlet weak var pinCode: CustomTextFieldView!
    @IBOutlet weak var cLandmarkView: CustomTextFieldView!
    
    @IBOutlet weak var yesButton: UIButton!
    @IBOutlet weak var noButton: UIButton!
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var maritalStatusLOV: LOVFieldView!
    @IBOutlet weak var residenseTypeLOV: LOVFieldView!
    
    
    private let TAG_GENDER      = 1000
    private let TAG_NAME        = 1001
    private let TAG_ADDRESS     = 1002
    private let TAG_HOUSE_NO    = 1003
    private let TAG_PINCODE     = 1004
    private let TAG_CITY        = 1004
    private let TAG_P_CITY      = 1005
    private let TAG_SALARY_DATE = 1006
    private let TAG_MSTATUS     = 1007
    private let TAG_RESIDENCE   = 1008
    private let TAG_INCOME      = 1009
    private let TAG_EMPLOYMENT  = 1010
    
    private let vModel = MissingDetailsVM()
    private var selectedLOVDic: [String: DropDown] = [:]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        vModel.callGetMissingDetails { isSuccess in
            self.doInitialConfigurations()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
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
    
    @IBAction func yesButtonAction(_ sender: UIButton) {
        yesButton.isSelected = true
        noButton.isSelected = false
        showHidePermanentAddressField()
    }
    
    @IBAction func noButtonAction(_ sender: UIButton) {
        yesButton.isSelected = false
        noButton.isSelected = true
        showHidePermanentAddressField(show: true)
    }
    
    private func doInitialConfigurations(){
        aadhaarNumber.isHidden = vModel.getAadhaarIsHidden()
        fathers_name.isHidden = vModel.getFatherNameIsHidden()
        monthlyIncomeView.isHidden = vModel.getMonthlyIncomeIsHidden()
        companyName.isHidden = vModel.getCompanyIsHidden()
        employmentTypeLOV.isHidden = vModel.getOccupationIsHidden()
        pan.isHidden = vModel.getPanIsHidden()
        email_id.isHidden = vModel.getEmailIsHidden()
        gender.isHidden = vModel.getGenderIsHidden()
        dob.isHidden = vModel.getDOBIsHidden()
        salaryDate.isHidden = vModel.getSalaryDateIsHidden()
        houseNumber.isHidden = vModel.getCurrentAddressIsHidden()
        houseLine1.isHidden = vModel.getCurrentAddressIsHidden()
        houseLine2.isHidden = vModel.getCurrentAddressIsHidden()
        city.isHidden = vModel.getCurrentAddressIsHidden()
        pinCode.isHidden = vModel.getCurrentAddressIsHidden()
        cLandmarkView.isHidden = vModel.getCurrentAddressIsHidden()
        permanemtAddressSelectionView.isHidden = vModel.getCurrentAddressIsHidden()
        showHideCurrentAddressField(show: !vModel.getCurrentAddressIsHidden())
        showHidePermanentAddressField(show: !vModel.getPermanentAddressIsHidden())
        maritalStatusLOV.isHidden = vModel.getMaritalStatusIsHidden()
        
        //Check only in case of sentinel app as otherwise all fields are by default hidden from Storyboard
#if SENTINEL
        residenseTypeLOV.isHidden = vModel.getResidenceTypeIsHidden()
#endif
                
        setData()
    }
    
    private func setData() {
                
        topLbl.text = "We would love to\nknow you even better"
        topLbl.textColor = Color.DARK_BLUE
        topLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        
        yesButton.setTitle("Yes", for: .normal)
        yesButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        noButton.setTitle("No", for: .normal)
        noButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        aadhaarNumber.setProperties(placeHolder: "Aadhaar Number", type: .AADHAAR, showLeftIcon: true, leftIcon: "pan_2")

        email_id.setProperties(placeHolder: "Personal Email ID", type: .Email, showLeftIcon: true, leftIcon: "mail_2")
        fathers_name.setProperties(placeHolder: "Father's Name", delegate: self, tag: TAG_NAME, showLeftIcon: true, leftIcon: "name")
        monthlyIncomeView.setProperties(placeHolder: "Monthly Income", type: .Number, delegate: self, tag: TAG_INCOME, showLeftIcon: true, leftIcon: "view_transaction_grey")
        companyName.setProperties(placeHolder: "Company Name", delegate: self, showLeftIcon: true, leftIcon: "company")
        pan.setProperties(placeHolder: "PAN Number", type: .PAN, showLeftIcon: true, showRightIcon: true, leftIcon: "pan_2")
        dob.setProperties(placeHolder: "Date of Birth", type: .DOB, showLeftIcon: true, showRightIcon: true, leftIcon: "dob_2")
        houseNumber.setProperties(placeHolder: "House/Flat No", type: .ADDRESS, delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        houseLine1.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        houseLine2.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pinCode.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        city.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: vModel.getCityArray(), showLeftIcon: true, leftIcon: "city")
        pHouseNoView.setProperties(placeHolder: "House/Flat No", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        pAddressL1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pAddressL2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pPincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        pCityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_P_CITY, delegate: self, optionArray: nil, showLeftIcon: true, leftIcon: "city")
        pLandmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        cLandmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        salaryDate.setLOVProperties(lovListTitle: "Salary Date", tag: TAG_SALARY_DATE, delegate: self, optionArray: StoredData.shared().dateDropDownArray(), showLeftIcon: true, leftIcon: "calendar_icon")
        
        employmentTypeLOV.setLOVProperties(lovListTitle: "Occupation", tag: TAG_EMPLOYMENT, delegate: self, optionArray: StoredData.shared().employmentDropDownArray(), showLeftIcon: true, leftIcon: "designation")

        gender.setLOVProperties(lovListTitle: "Gender", tag: TAG_GENDER, delegate: self, optionArray: StoredData.shared().genderDropDownArray(), showLeftIcon: true, leftIcon: "gender")

        maritalStatusLOV.setLOVProperties(lovListTitle: "Marital Status", tag: TAG_MSTATUS, delegate: self, optionArray: StoredData.shared().maritalStatusDropDownArray(), showLeftIcon: true, leftIcon: "marital_status")
        
        residenseTypeLOV.setLOVProperties(lovListTitle: "Residence Type", tag: TAG_RESIDENCE, delegate: self, optionArray: StoredData.shared().residenceTypeDropDownArray(), showLeftIcon: true, leftIcon: "residence_icon")
        
        staticLabel.text = "Is your permanent address same as the current address?"
        staticLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        pTopLbl.textColor = Color.DARK_BLUE
        pTopLbl.font = CustomFont.shared().GETFONT_REGULAR(25)

        cTopLbl.textColor = Color.DARK_BLUE
        cTopLbl.font = CustomFont.shared().GETFONT_REGULAR(25)
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
    }
    
    private func showHideCurrentAddressField(show: Bool = false) {
        houseNumber.isHidden = !show
        houseLine1.isHidden = !show
        houseLine2.isHidden = !show
        city.isHidden = !show
        pinCode.isHidden = !show
        cLandmarkView.isHidden = !show
        cTopLbl.text = show ? "\nCurrent Address" : ""
    }
    
    private func showHidePermanentAddressField(show: Bool = false) {
        refreshFields()
        pHouseNoView.isHidden = !show
        pAddressL1View.isHidden = !show
        pAddressL2View.isHidden = !show
        pPincodeView.isHidden = !show
        pCityLOV.isHidden = !show
        pLandmarkView.isHidden = !show
        
        pTopLbl.text = show ? "Permanent Address" : ""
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
        
        vModel.params["mode"] = "missing_details"
        
        if let productID = StoredData.shared().productID {
            vModel.params["product_id"] = productID
        }
        
        var metaData = [String : Any]()
        
        if !fathers_name.isHidden {
            vModel.params["fathers_name"] = fathers_name.getFieldValue()
            metaData["parent_name"]  = fathers_name.getCopyPasteFlag()
        }
        if !email_id.isHidden {
            vModel.params["email_id"] = email_id.getFieldValue()
            metaData["email"]  = email_id.getCopyPasteFlag()
        }
        if !monthlyIncomeView.isHidden {
            vModel.params["salary"] = monthlyIncomeView.getFieldValue()
            metaData["salary"]  = monthlyIncomeView.getCopyPasteFlag()
        }
        if !companyName.isHidden {
            vModel.params["company_name"] = companyName.getFieldValue()
            metaData["company_name"]  = companyName.getCopyPasteFlag()
        }
        if !employmentTypeLOV.isHidden {
            vModel.params["occupation"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_EMPLOYMENT)"]?.code)
        }
        if !dob.isHidden {
            vModel.params["dob"] = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: dob.getFieldValue(), outputFormat: Constants.DATE_FORMAT_SERVICE)
        }
        if !gender.isHidden {
            vModel.params["gender"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_GENDER)"]?.code)
        }
        if !pan.isHidden {
            vModel.params["pan"] = pan.getFieldValue()
            metaData["pan_number"]  = pan.getCopyPasteFlag()
        }
        if !salaryDate.isHidden {
            vModel.params["salary_date"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_SALARY_DATE)"]?.name)
        }
        if !houseNumber.isHidden {
            vModel.params["house_flat_no"] = houseNumber.getFieldValue()
            metaData["house"]  = houseNumber.getCopyPasteFlag()
        }
        if !houseLine1.isHidden {
            vModel.params["address_line_1"] = houseLine1.getFieldValue()
            metaData["address_line_1"]  = houseLine1.getCopyPasteFlag()
        }
        if !houseLine2.isHidden {
            vModel.params["address_line_2"] = houseLine2.getFieldValue()
            metaData["address_line_2"]  = houseLine2.getCopyPasteFlag()
        }
        if !city.isHidden {
            vModel.params["city"] = CommonUtils.shared().getValidatedString(string:selectedLOVDic["\(TAG_CITY)"]?.name)
        }
        if !pinCode.isHidden {
            vModel.params["pin_code"] = pinCode.getFieldValue()
            metaData["pin_code"]  = pinCode.getCopyPasteFlag()
        }
        if !cLandmarkView.isHidden {
            vModel.params["landmark"] = cLandmarkView.getFieldValue()
            metaData["landmark"]  = cLandmarkView.getCopyPasteFlag()
        }
        if !aadhaarNumber.isHidden {
            vModel.params["aadhar_number"] = aadhaarNumber.getFieldValue()
            metaData["aadhaar"]  = aadhaarNumber.getCopyPasteFlag()
        }
        
        if !vModel.getPermanentAddressIsHidden() {
            vModel.params["permanent_address_check"] = 0
            vModel.params["permanent_house_flat_no"] = pHouseNoView.getFieldValue()
            vModel.params["permanent_address_line_1"] = pAddressL1View.getFieldValue()
            vModel.params["permanent_address_line_2"] = pAddressL2View.getFieldValue()
            vModel.params["permanent_pin_code"] = pPincodeView.getFieldValue()
            vModel.params["permanent_city"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_P_CITY)"]?.name)
            vModel.params["permanent_landmark"] = pLandmarkView.getFieldValue()
            
            metaData["house_permanent"]             = pHouseNoView.getCopyPasteFlag()
            metaData["address_line_1_permanent"]    = pAddressL1View.getCopyPasteFlag()
            metaData["address_line_2_permanent"]    = pAddressL2View.getCopyPasteFlag()
            metaData["pin_code_permanent"]          = pPincodeView.getCopyPasteFlag()
            metaData["landmark"]                    = pLandmarkView.getCopyPasteFlag()
        }
        else if !vModel.getCurrentAddressIsHidden() {
            vModel.params["permanent_address_check"] = 1
        }
        
        if !maritalStatusLOV.isHidden {
            vModel.params["marital_status"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_MSTATUS)"]?.name)
        }
        
        if !residenseTypeLOV.isHidden {
            vModel.params["resident_type"] = CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_RESIDENCE)"]?.name)
        }
        
        vModel.params["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)
    }
}

extension MissingDetailsVC: CustomTFViewDelegate {
    
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_NAME {
            return text.validateName
        }
        return true
    }
}

extension MissingDetailsVC: SelectedLOVDelegate {
    
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}

extension MissingDetailsVC : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if !email_id.isHidden, !email_id.getFieldValue().isValidEmail{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMAILID)
            return
        }
        if !fathers_name.isHidden, fathers_name.getFieldValue().isEmpty{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_FATHER_NAME)
            return
        }
        if !monthlyIncomeView.isHidden, monthlyIncomeView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.MONTHLY_INCOME)
            return
        }
        if !companyName.isHidden, companyName.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_COMPANY_NAME)
            return
        }
        if !aadhaarNumber.isHidden, !(aadhaarNumber.getFieldValue().count == 12) {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_AADHAAR)
            return
        }
        if !pan.isHidden, !pan.getFieldValue().validatePAN {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PAN)
            return
        }
        if !dob.isHidden, dob.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_DOB)
            return
        }
        if !salaryDate.isHidden, selectedLOVDic["\(TAG_SALARY_DATE)"] == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_SALARY)
        }
        if !employmentTypeLOV.isHidden, selectedLOVDic["\(TAG_EMPLOYMENT)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMP_TYPE)
            return
        }
        if !gender.isHidden, selectedLOVDic["\(TAG_GENDER)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_GENDER)
            return
        }
        if !maritalStatusLOV.isHidden, selectedLOVDic["\(TAG_MSTATUS)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_MSTATUS)
            return
        }
        
        if !houseNumber.isHidden, !houseNumber.getFieldValue().isEmpty, houseNumber.getFieldValue().count < 2 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
            return
        }
        if !houseLine1.isHidden, houseLine1.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
            return
        }
        if !city.isHidden, selectedLOVDic["\(TAG_CITY)"]?.name == nil{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
            return
        }
        if !pinCode.isHidden, pinCode.getFieldValue().count < Constants.PIN_CODE_LENGTH{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
        if !cLandmarkView.isHidden, cLandmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH{
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
            return
        }
        
        if !permanemtAddressSelectionView.isHidden {
            if noButton.isSelected {
                if !pHouseNoView.isHidden, !pHouseNoView.getFieldValue().isEmpty, pHouseNoView.getFieldValue().count < 2 {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_HOUSE_FLAT)
                    return
                }
                else if !pAddressL1View.isHidden, pAddressL1View.getFieldValue().isEmpty {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS_1)
                    return
                }
                else if !pCityLOV.isHidden, selectedLOVDic["\(TAG_P_CITY)"]?.name == nil {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
                    return
                }
                else if !pPincodeView.isHidden, pPincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
                    return
                }
                else if !pLandmarkView.isHidden, pLandmarkView.getFieldValue().isEmpty {
                    CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
                    return
                }
                else if !pLandmarkView.isHidden, pLandmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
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
            
        if !residenseTypeLOV.isHidden, selectedLOVDic["\(TAG_RESIDENCE)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_RESIDENCE_TYPE)
            return
        }
        
        setPostParams()
        vModel.callSubmitMissingDetails(showLoader: true, params: vModel.params)
    }
}
