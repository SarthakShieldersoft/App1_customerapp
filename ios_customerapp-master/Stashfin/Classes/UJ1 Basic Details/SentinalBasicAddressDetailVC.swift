//
//  SentinalBasicAddressDetailVC.swift
//  Stashfin
//
//  Created by Mac on 16/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class SentinalBasicAddressDetailVC: UIViewController {
    
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var staticLabel: UILabel!
    @IBOutlet weak var houseNumerView: CustomTextFieldView!
    @IBOutlet weak var addressLine1View: CustomTextFieldView!
    @IBOutlet weak var pincodeView: CustomTextFieldView!
    @IBOutlet weak var cityLOV: LOVFieldView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var pHouseNoView: CustomTextFieldView!
    @IBOutlet weak var pAddressL1View: CustomTextFieldView!
    @IBOutlet weak var pAddressL2View: CustomTextFieldView!
    @IBOutlet weak var pPincodeView: CustomTextFieldView!
    @IBOutlet weak var pCityLOV: LOVFieldView!
    @IBOutlet weak var pLandmarkView: CustomTextFieldView!
    @IBOutlet weak var pTopLbl: UILabel!
    
    private let TAG_ADDRESS     = 1000
    private let TAG_CO          = 1001
    private let TAG_PINCODE     = 1002
    private let TAG_CITY        = 1003
    private let TAG_HOUSE_NO    = 1004
    private let TAG_ADDRESS_1   = 1005
    private let TAG_ADDRESS_2   = 1006
    private let TAG_P_CITY      = 1007
    
    private var selectedLOVDic: [String: DropDown] = [:]
    
    //Since cityMasterArray copy is passed by reference through cityArray in cityLOV so we have create two seperate copy for cityLOV and pCityLOV otherwise same selection appear for both cityLOV and pCityLOV
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    private let pCityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_ADDRESS.rawValue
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
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSMutableAttributedString(string: "Enter Your\nOffice Address", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(30), .foregroundColor: Color.DARK_BLUE]))
        staticLabel.attributedText = attributedText
        
        houseNumerView.setProperties(placeHolder: "C/O", type: .Text, delegate: self, tag: TAG_CO, showLeftIcon: true, leftIcon: "address")
        addressLine1View.setProperties(placeHolder: "Address", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "address")
        pincodeView.setProperties(placeHolder: "Office Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        
        cityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, showLeftIcon: true, leftIcon: "city")
        
        pTopLbl.text = "Enter Permanent Address as\nper Aadhaar"
        pTopLbl.textColor = Color.DARK_BLUE
        pTopLbl.font = CustomFont.shared().GETFONT_REGULAR(25)
        
        pHouseNoView.setProperties(placeHolder: "House/Flat No", delegate: self, tag: TAG_HOUSE_NO, showLeftIcon: true, leftIcon: "address")
        pAddressL1View.setProperties(placeHolder: "Address Line-1", delegate: self, tag: TAG_ADDRESS_1, showLeftIcon: true, leftIcon: "address")
        pAddressL2View.setProperties(placeHolder: "Address Line-2", delegate: self, tag: TAG_ADDRESS_2, showLeftIcon: true, leftIcon: "address")
        pPincodeView.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        pCityLOV.setLOVProperties(lovListTitle: "City", tag: TAG_P_CITY, delegate: self, optionArray: pCityArray, showLeftIcon: true, leftIcon: "city")
        pLandmarkView.setProperties(placeHolder: "Landmark", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "landmark_icon")
        
        buttonView.setProperties(nextBtnTitle: "Next", delegate: self)
    }
    
    private func callSubmitService() {
        
        var param: [String: Any] = ["mode"                      : "basic_detail_2",
                                    "house_flat_no"             : houseNumerView.getFieldValue(),
                                    "address_line_1"            : addressLine1View.getFieldValue(),
                                    "pin_code"                  : pincodeView.getFieldValue(),
                                    "city"                      : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name),
                                    "landmark"                  : "",
                                    "permanent_address_check"   : 0,
                                    "permanent_house_flat_no"   : pHouseNoView.getFieldValue(),
                                    "permanent_address_line_1"  : pAddressL1View.getFieldValue(),
                                    "permanent_address_line_2"  : pAddressL2View.getFieldValue(),
                                    "permanent_pin_code"        : pPincodeView.getFieldValue(),
                                    "permanent_city"            : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_P_CITY)"]?.name),
                                    "permanent_landmark"        : pLandmarkView.getFieldValue()
        ]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        let metaData: [String : Any] = ["house_flat_no"     : houseNumerView.getCopyPasteFlag(),
                                        "address_line_1"    : addressLine1View.getCopyPasteFlag(),
                                        "pin_code"          : pincodeView.getCopyPasteFlag(),
                                        "p_house_flat_no"   : pHouseNoView.getCopyPasteFlag(),
                                        "p_address_line_1"  : pAddressL1View.getCopyPasteFlag(),
                                        "p_address_line_2"  : pAddressL2View.getCopyPasteFlag(),
                                        "p_pin_code"        : pPincodeView.getCopyPasteFlag(),
                                        "p_landmark"        : pLandmarkView.getCopyPasteFlag()
        ]
        
        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)
        
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                
                if let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().navigateToScreen(id: page, response: dictionary)
                }
                else{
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
}

extension SentinalBasicAddressDetailVC: SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
    }
}

extension SentinalBasicAddressDetailVC: CustomTFViewDelegate {
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_ADDRESS {
            return text.isAlphanumericSpecial && text.count <= 100
        }
        else if tag == TAG_CO {
            return text.isAlphanumericSpecial && text.count <= 50
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        return true
    }
}

extension SentinalBasicAddressDetailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if !houseNumerView.getFieldValue().isEmpty && houseNumerView.getFieldValue().count < 2 {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_VALID_CO)
            return
        }
        else if addressLine1View.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OFC_ADDRESS)
            return
        }
        else if pincodeView.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_OFC_PIN)
            return
        }
        else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
            return
        }
        
        else if !pHouseNoView.getFieldValue().isEmpty && pHouseNoView.getFieldValue().count < 2 {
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
        
        callSubmitService()
    }
}

