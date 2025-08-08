//
//  AddressVerificationViewModel.swift
//  Stashfin
//
//  Created by Kshitij Negi on 15/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
class AddressVerificationViewModel {
    
    var avDataModel = AVDataModel()
    
    func pushViewController(urlType: URLType){
        // TO DO :
        // Push to the desired view controller
        callVerifyAddressService(urlType: urlType)
    }
    
    func callVerifyAddressService(urlType: URLType) {
        
        let param: [String : Any] = ["mode" : "addressVerification"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["redirect_url"] as? String {
                    let vc = WebPageVC()
                    vc.setData(url: url, urlType: urlType)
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
}

/*
 {"http_code":200,"status":"success","landing_page":"enach","stasheasy_site":"https:\/\/uat.stashfin.com\/","redirect_url":"https:\/\/uat.stashfin.com\/","enach_url":"https:\/\/dev.stashfin.com\/surl\/BjprCz?source=app","account_no":"454545454545","ifsc_code":"UTIB0002587","bank_name":"Axis Bank","enach_skip":0,"help_video_link":"9MbyILz_WnA"}
 */
