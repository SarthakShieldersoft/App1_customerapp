//
//  RequestCallbackViewModel.swift
//  Stashfin
//
//  Created by Kethan on 10/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import Bond
import UIKit

class RequestCallbackViewModel {

    let callBackDescription = Observable<String?>("")
    let callBackViewHidden = Observable(false)
    let showLoader = Observable(false)
    let openChatBot = Observable(false)

    func onTapCallback() {
        var param = [String : String]()
        param["mode"] = "request_callback"
        
        if CallBack_Current_Screen.shared.screenName != "" {
            param["landing_page"] = CallBack_Current_Screen.shared.screenName
        }
        
#if SENTINEL
        param["app_type"] = "army"
#endif
        
        self.showLoader.value = true
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: false, success: { [weak self] (header, responseObj) in
            
            self?.showLoader.value = false
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: RequestCallbackModel.self) { [weak self] data in
                    
                    if data.status == "success" {
                        self?.callBackViewHidden.value = true
                        self?.callBackDescription.value = data.waitingMessage
                    }
                }
            }
            
        }, failure: { [weak self] (error, responseObj) in
            self?.showLoader.value = false
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
        }, noNetwork: { [weak self] (error) in
            self?.showLoader.value = false
        })
    }
}
