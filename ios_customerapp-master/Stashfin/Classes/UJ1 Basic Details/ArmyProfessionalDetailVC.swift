//
//  ArmyProfessionalDetailVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 01/07/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ArmyProfessionalDetailVC: UIViewController {
    
    
    @IBOutlet weak var unitName: CustomTextFieldView!
    @IBOutlet weak var employeeNumber: CustomTextFieldView!
    @IBOutlet weak var rank: LOVFieldView!
    @IBOutlet weak var unitAddress : CustomTextFieldView!
    @IBOutlet weak var pincode : CustomTextFieldView!
    @IBOutlet weak var stateLovList : LOVFieldView!
    @IBOutlet weak var cityLovList : LOVFieldView!
    @IBOutlet weak var landmark : CustomTextFieldView!
    @IBOutlet weak var nextButton : NextButtonView!
    
    
    private let TAG_NAME        = 1000
    private let TAG_CITY        = 1002
    private let TAG_COMPANY     = 1003
    private let TAG_ARMY_RANK   = 1004
    private let TAG_ADDRESS     = 1005
    private let TAG_PINCODE     = 1006
    private let TAG_EMP_NUM     = 1007
    private let TAG_STATE       = 1008
    
    
    private var selectedLOVDic: [String: DropDown] = [:]
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    private let stateArray = StoredData.shared().stateMasterArray.map { $0.copy() as! DropDown }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        getArmyRankDropDown()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Professional details", showRightMenu: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func doInitialConfigurations() {
        unitName.setProperties(placeHolder: "Office / Unit Name", type: .Text, tag: TAG_NAME, showLeftIcon: true, leftIcon: "unit Name")
        employeeNumber.setProperties(placeHolder: "Employee Number", type: .Text, delegate: self, tag: TAG_EMP_NUM, showLeftIcon: true, showRightIcon: false, leftIcon: "employee Number")
        rank.setLOVProperties(lovListTitle: "Rank / Designation", tag: TAG_ARMY_RANK, delegate: self, optionArray:[], showLeftIcon: true, leftIcon: "rank")
        unitAddress.setProperties(placeHolder: "Office / Unit Address", delegate: self, tag: TAG_ADDRESS, showLeftIcon: true, leftIcon: "unit address")
        pincode.setProperties(placeHolder: "Pin Code", type: .Number, delegate: self, tag: TAG_PINCODE, showLeftIcon: true, leftIcon: "pin_location_icon")
        stateLovList.setLOVProperties(lovListTitle: "State", tag: TAG_STATE , delegate: self, optionArray: stateArray, enable: true, showLeftIcon: true, leftIcon: "city")
        cityLovList.setLOVProperties(lovListTitle: "City", tag: TAG_CITY, delegate: self, optionArray: cityArray, enable: true, showLeftIcon: true, leftIcon: "city")
        landmark.setProperties(placeHolder: "Landmark", type: .Text, tag: TAG_NAME, showLeftIcon: true, leftIcon: "landmark_icon")
        nextButton.setProperties(nextBtnTitle: "Next", delegate: self)
    }
    
    private func getArmyRankDropDown() {
        
        let param: [String: Any] = ["mode" : "army_designation"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: false, allowOfflineAlert: false, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any], let lArray = dictionary["designation"] as? [[String : Any]] {
                
                let array = lArray.map { obj -> DropDown in
                    return DropDown(code: CommonUtils.shared().getValidatedString(string: obj["id"]), name: CommonUtils.shared().getValidatedString(string: obj["designation"]))
                }
                
                self.rank.resetLOVWith(list: array)
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private  func submitArmyProffessionalDetails(){

        
        let param: [String: Any] = ["mode" : "professional_details_army",
                                    "unit_name"     : unitName.getFieldValue(),
                                    "emp_number"    : employeeNumber.getFieldValue(),
                                    "rank"          :  CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_ARMY_RANK)"]?.code),
                                    "unit_pin"          : pincode.getFieldValue(),
                                    "unit_city"              : CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_CITY)"]?.name),
                                    "unit_landmark"          : landmark.getFieldValue(),
                                    "unit_state" :  CommonUtils.shared().getValidatedString(string: selectedLOVDic["\(TAG_STATE)"]?.name),
                                    "unit_address" : unitAddress.getFieldValue()
        ]
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, allowOfflineAlert: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] , let page = dictionary["landing_page"] as? String{
                CommonHandler.shared().navigateToScreen(id: page)
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
}

extension ArmyProfessionalDetailVC : NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        
        if unitName.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_NAME)
            return
        }
        else if employeeNumber.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_EMP_NUM)
            return
        }
        else if selectedLOVDic["\(TAG_ARMY_RANK)"]?.name == nil {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ARMY_RANK)
            return
        }
        else if unitAddress.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_ADDRESS)
            return
        }
        else if pincode.getFieldValue().count < Constants.PIN_CODE_LENGTH {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_PIN)
            return
        }
//        else if selectedLOVDic["\(TAG_CITY)"]?.name == nil {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_CITY)
//            return
//        }
//        else if selectedLOVDic["\(TAG_STATE)"]?.name == nil {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_STATE)
//            return
//        }
//        else if landmark.getFieldValue().isEmpty {
//            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_LANDMARK)
//            return
//        }
        
        submitArmyProffessionalDetails()
    }

    
}

extension ArmyProfessionalDetailVC : SelectedLOVDelegate {
    
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        selectedLOVDic["\(btntag)"] = selectedObj
        
        if btntag == TAG_STATE {
            if let dd = selectedLOVDic["\(TAG_STATE)"] {
                selectedLOVDic["\(TAG_CITY)"] = nil
                cityLovList.resetLOVWith(parentKey: dd.code, list: cityArray)
            }
        }
    }
}

extension ArmyProfessionalDetailVC : CustomTFViewDelegate {
    func textFieldEditing(text: String, tag: Int) -> Bool {
        if tag == TAG_ADDRESS {
            return text.isAlphanumericSpecial && text.count <= Constants.ADDRESS_LENGTH
        }
        else if tag == TAG_PINCODE {
            return text.count <= Constants.PIN_CODE_LENGTH
        }
        return true
    }
        
    func validateFields() {
        
    }
}
