//
//  MissingDetailsVM.swift
//  Stashfin
//
//  Created by Mac on 05/12/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation

class MissingDetailsVM {
    
    var dModel : MissingDetailsDataModel?
    var params = [String:Any]()
    
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    func callGetMissingDetails(showLoader: Bool = true, success:@escaping (_ isSuccess: Bool) -> Void){
        
        let param = ["mode" : "check_missing_details"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary , type: MissingDetailsDataModel.self) { data in
                    self.dModel = data
                    success(true)
                }
            }
        }, failure: { (error, responseObj) in
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            success(false)
            
        }, noNetwork: { (noNetwork) in
            success(false)
        })
    }
    
    func callSubmitMissingDetails(showLoader : Bool = true , params : [String:Any]){
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params , autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let success = dictionary["status"] as? String , success.lowercased() == "success" {
                    
                    if let landingPage = dictionary["landing_page"] as? String {
                        CommonHandler.shared().navigateToScreen(id:landingPage)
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
    
    func getCityArray() -> [DropDown]{
        return cityArray
    }
    
    func getFatherNameIsHidden() -> Bool {
        if let val = dModel?.fathers_name, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getMonthlyIncomeIsHidden() -> Bool {
        if let val = dModel?.salary, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getOccupationIsHidden() -> Bool {
        if let val = dModel?.occupation, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getPanIsHidden() -> Bool{
        if let val = dModel?.pan, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getEmailIsHidden() -> Bool{
        if let val = dModel?.email_id, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getCompanyIsHidden() -> Bool {
        if let val = dModel?.company_name, !val.isEmpty {
            return true
        }
        return false

    }
    
    func getGenderIsHidden() -> Bool{
        if let val = dModel?.gender, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getDOBIsHidden() -> Bool{
        if let val = dModel?.dob, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getPincodeIsHidden() -> Bool{
        if let val = dModel?.pin_code, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getCityIsHidden() -> Bool {
        if let val = dModel?.city, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getCurrentAddressIsHidden() -> Bool {
        if let val = dModel?.current_address, val == true {
            return false
        }
        return true
    }
    
    func getPermanentAddressIsHidden() -> Bool {
        let currentAddress = dModel?.current_address ?? false
        let parmanentAddress = dModel?.permanent_address ?? false
        if  parmanentAddress == true && currentAddress == false {
            return false
        }
        return true
    }
    
    func getSalaryDateIsHidden() -> Bool {
        if let val = dModel?.salary_date?.get(), !val.isEmpty {
            return true
        }
        return false
    }
    
    func getAadhaarIsHidden() -> Bool {
        if let val = dModel?.aadhar_number, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getMaritalStatusIsHidden() -> Bool{
        if let val = dModel?.marital_status, !val.isEmpty {
            return true
        }
        return false
    }
    
    func getResidenceTypeIsHidden() -> Bool{
        if let val = dModel?.resident_type, !val.isEmpty {
            return true
        }
        return false
    }
}
