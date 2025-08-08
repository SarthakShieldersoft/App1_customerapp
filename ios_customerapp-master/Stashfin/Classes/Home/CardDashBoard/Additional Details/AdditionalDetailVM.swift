//
//  AdditionalDetailVM.swift
//  Stashfin
//
//  Created by Kshitij Negi on 12/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation

class AdditionalDetailVM {
    
    var dModel : AdditionalDetailsModel?
    var params = [String:Any]()
    
    private let cityArray = StoredData.shared().cityMasterArray.map { $0.copy() as! DropDown }
    
    func callSubmitMissingDetails(showLoader : Bool = true , params : [String:Any]){
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: params , autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let success = dictionary["status"] as? String , success.lowercased() == "success" {
                    if let okyc = dictionary["okyc_required"] as? Bool , let  addressRequired = dictionary["address_verify_required"] as? Bool {
                        if okyc == true {
                            let param: [String: Any] = ["mode" : "oKycVerification"]
                            
                            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                                
                                if let dictionary = responseObj as? [String : Any] {
                                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                                        let vc = WebPageVC()
                                        vc.setData(url: url, urlType: .OKYC_FROM_HOME)
                                        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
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
                        else if addressRequired == true {
                            
                            let param: [String : Any] = ["mode" : "addressVerification"]
                            
                            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                                
                                if let dictionary = responseObj as? [String : Any] {
                                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                                        let vc = WebPageVC()
                                        vc.setData(url: url, urlType: .VERIFY_ADDRESS_HOME)
                                        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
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
                        else {
                            CommonHandler.shared().homeNavController.popViewController(animated: true)
                        }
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
    
    func getFatherNameIsHidden() -> Bool{
        
        if (dModel?.fathers_name == nil) {
            return false
        }
        if let fatherName = dModel?.fathers_name , fatherName == true {
            return false
        }
        return true
    }
    
    func getPanIsHidden() -> Bool{
        if (dModel?.pan == nil) {
            return false
        }
        if let pan = dModel?.pan , pan == true {
            return false
        }
        
        return true
    }
    
    func getIsEmailIsHidden() -> Bool{
        if (dModel?.email == nil) {
            return false
        }
        if let email = dModel?.email , email == true {
            return false
        }
        return true
    }
    
    func getGenderIsHidden() -> Bool{
        if (dModel?.gender == nil) {
            return false
        }
        if let gender = dModel?.gender , gender == true {
            return false
        }
        return true
    }
    
    func getDOBIsHidden() -> Bool{
        if (dModel?.dob == nil) {
            return false
        }
        if let dob = dModel?.dob , dob == true {
            return false
        }
        return true
    }
    
    func getPincodeIsHidden() -> Bool{
        if (dModel?.pin_code == nil) {
            return false
        }
        
        if let pincode = dModel?.pin_code , pincode == true {
            return false
        }
        return true
    }
    
    func getCityIsHidden() -> Bool {
        if (dModel?.city == nil) {
            return false
        }
        
        if let city = dModel?.city , city == true {
            return false
        }
        return true
    }
    
    func getCurrentAddressIsHidden() -> Bool {
        
        if ((dModel?.current_address) != nil && dModel?.current_address == true) {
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
}
