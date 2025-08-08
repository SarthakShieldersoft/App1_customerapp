//
//  UpdateAddressVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class UpdateAddressVC: UIViewController {
    
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var houseNumerView: CustomTextFieldView!
    @IBOutlet weak var addressLine1View: CustomTextFieldView!
    @IBOutlet weak var addressLine2View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var cityView: CustomTextFieldView!
//    @IBOutlet weak var cityLOV: LOVFieldView!
//    @IBOutlet weak var stateLOV: LOVFieldView!
    @IBOutlet weak var landmarkView: CustomTextFieldView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var addressFormatButton: UIButton!
    
    private let TAG_ADDRESS     = 1000
    private let TAG_HOUSE_NO    = 1001
    private let TAG_PINCODE     = 1002
//    private let TAG_CITY        = 1003
//    private let TAG_STATE       = 1004
    
    private var textPopupView: CustomPopupView!
    private var selectedLOVDic: [String: DropDown] = [:]
    
//    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
//    private let stateArray = StoredData.shared().stateMasterArray.map { $0.copy() as! DropDown }
    
    private var cityName: String?

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        addressInfo()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        staticLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        staticLabel.text = "Please provide your residential details as per your Aadhaar Card"
        
        houseNumerView.setProperties(placeHolder: "House/Flat No", type: .ADDRESS, delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, showRightIcon: false, leftIcon: "address")
        addressLine1View.setProperties(placeHolder: "Address Line 1", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        addressLine2View.setProperties(placeHolder: "Address Line 2", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        cityView.setProperties(placeHolder: "City (State)", type: .Text, enabled: false, showLeftIcon: true, leftIcon: "city")
//        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
//        stateLOV.setLOVProperties(lovListTitle: "State", tag: TAG_STATE, delegate: self, optionArray: stateArray, showLeftIcon: true, leftIcon: "city")
        landmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        
        buttonView.setProperties(nextBtnTitle: "Update Address", delegate: self)
        addressFormatButton.setTitle("View Address Format", for: .normal)
        addressFormatButton.setUnderline()
    }
    
    private func setCityFromPinCode(pincode: String, handler: @escaping(_ cityName: String, _ fieldValue: String) -> Void) {
        Webservices.shared().getCityFromPincode(pincode: pincode) { parsedJson in
            if let dictionary = parsedJson, let city = dictionary["city_name"] as? String, let state = dictionary["state_name"] as? String {
                handler(city, "\(city) (\(state))")
            }
            else {
                handler("", "")
            }
        }
    }

    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"              : "update_address_on_bureau_error",
                                    "house_flat_no"     : houseNumerView.getFieldValue(),
                                    "address_line_1"    : addressLine1View.getFieldValue(),
                                    "address_line_2"    : addressLine2View.getFieldValue(),
                                    "pin_code"          : pincodeView.getFieldValue(),
                                    "city"              : CommonUtils.shared().getValidatedString(string: cityName),
                                    "landmark"          : landmarkView.getFieldValue()]
        
        let metaData: [String : Any] = ["office_address"        : houseNumerView.getCopyPasteFlag(),
                                        "office_address_line_1" : addressLine1View.getCopyPasteFlag(),
                                        "office_address_line_2" : addressLine2View.getCopyPasteFlag(),
                                        "pin_code"              : pincodeView.getCopyPasteFlag(),
                                        "landmark"              : landmarkView.getCopyPasteFlag()]

        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)

        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            /*
             {"message":"Success","landing_page":"check_eligibility","check_eligibility_timer":10,"status":"success"}
             */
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
    
    @IBAction func addressFormatButtonAction(_ sender: Any) {
        
        let htmlStr = "<html><body><center><p><strong>Please ensure that the address that you have mentioned is as per the Stashfin Address Format.</strong></p></center><p>Address: J-201, Press Enclave, Malviya Nagar</br>Landmark: JLN Stadium</br>State: Delhi-NCR</br>City: New Delhi</br>PIN Code: 110017</p></body></html>"
        
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView?.setProperties(title: "", message: htmlStr, showHeaderImage: true, headerImage: "pickup_confirm", nextButtonTitle: "Confirm")
        self.textPopupView.showPopup()
    }
}

extension UpdateAddressVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
        
//        if btntag == TAG_STATE {
//            selectedLOVDic["\(TAG_CITY)"] = nil
//            cityLOV.resetLOVWith(parentKey: selectedObj.code, list: cityArray)
//        }
    }
}


extension UpdateAddressVC: CustomTFViewDelegate {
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
            let val = text.count <= Constants.PIN_CODE_LENGTH
            
            if val {
                if text.count == Constants.PIN_CODE_LENGTH {
                    setCityFromPinCode(pincode: text) { cityName, fieldValue in
                        self.cityView.setFieldValue(text: fieldValue)
                        self.cityName = cityName
                    }
                }
                else {
                    self.cityView.setFieldValue(text: "")
                    self.cityName = ""
                }
            }
            
            return val
        }
        return true
    }
    
    func addressInfo() {
        
        let htmlStr = "<html><body><center><strong><p>Update your Address to proceed with your loan Application.</p><p>Please make sure that your address is as per the following format :</p></strong></center><p>1. Mention <em>house Number, Street Number, Locality and City </em>in the Address fields.</p><p>2. Sepatate the different parts of your address by using commas (,).</p><p>3. PIN Code should be mentioned in the PIN Code field, and not in the Address field.</p>A sample of a proper address is:</br><strong>Address: J-201, Press Enclave, Malviya Nagar</br>Landmark: JLN Stadium</br>State: Delhi-NCR</br>City: New Delhi</br>PIN Code: 110017</strong></p><center><strong><em>*An incorrect address might lead to your application being rejected.</em></strong></center></body></html>"
        
        if self.textPopupView == nil {
            self.textPopupView = .fromNib()
            self.textPopupView?.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.view.addSubview(self.textPopupView)
        }
        self.textPopupView?.setProperties(title: "", message: htmlStr, showHeaderImage: true, headerImage: "pickup_confirm", nextButtonTitle: "Update Address")
        self.textPopupView.showPopup()
    }
}

extension UpdateAddressVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if !houseNumerView.getFieldValue().isEmpty && houseNumerView.getFieldValue().count < 2 {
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
//        else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
//            return
//        }
        else if landmarkView.getFieldValue().count < Constants.LANDMARK_MIN_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK_LESS_10)
            return
        }
        
        callSubmitService()
    }
}

