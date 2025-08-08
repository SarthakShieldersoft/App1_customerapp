//
//  RaiseRequestVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 04/05/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class RaiseRequestVC: UIViewController {
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var requestTextView: UITextView!
    @IBOutlet weak var nxtButton : NextButtonView!

    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Track Your Card", showBack: true, showMenu: false, showRightMenu: false, showSnoozeOption: true, showNotificationIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }

    private func doInitialConfigurations(){
        titleLbl.font = CustomFont.shared().GETFONT_REGULAR(18)
        titleLbl.text = "Raise a request"
        
        requestTextView.placeholder = "Write here"
        requestTextView.font = CustomFont.shared().GETFONT_REGULAR(18)
        requestTextView.addViewBorder(borderColor: UIColor.lightGray.cgColor , borderWith: 1.0, borderCornerRadius: 10.0)
        
        nxtButton.setProperties(nextBtnTitle: "Submit", delegate: self, isEnabled: true)
    }
}

extension RaiseRequestVC : NextButtonDelegate {
   
    func nextButtonAction(tag: Int) {
        requestTextView.resignFirstResponder()
        
        if requestTextView.text.isEmpty || requestTextView.text.count <= 10 {
            CommonAlert.shared().showAlert(message: "Please enter at least 10 characters in Raise a request")
        }
        else {
            raiseRequestService()
        }
    }
    
    private func raiseRequestService() {
        
        let param: [String: String] = ["mode"               : "raise_ticket",
                                       "app_version"        : ServiceUrl.API_VERSION,
                                       "device_id"          : CommonUtils.shared().getDeviceID(),
                                       "ticket_type"        : "1",
                                       "phone"              : CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.phone),
                                       "feedback_comment"   : requestTextView.text]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "TrackCardRequestStatusVC", storyboardName: Storyboard.HOME)
            CommonHandler.shared().currentNavController.pushViewController( vc, animated: true)

            //When we click on this text and go in raise ticket to Raise a ticket, then after successful raise ticket please hide this text with some local handling, so that user will not raise duplicate tickets untill cardOverview API called
            StoredData.shared().cardDataModel?.card_not_received = "false"

        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}
