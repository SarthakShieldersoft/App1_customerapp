//
//  ReferenceVC.swift
//  Stashfin
//
//  Created by Mac New on 02/11/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ReferenceVC: UIViewController {

    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    @IBOutlet weak var reference1: ReferenceView!
    @IBOutlet weak var reference1Height: NSLayoutConstraint!
    
    @IBOutlet weak var reference2: ReferenceView!
    @IBOutlet weak var reference2Height: NSLayoutConstraint!

    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.PROFILE_REFERENCE.rawValue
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
    
        headingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(21)
        headingLabel.text = "Reference Details"

        descriptionLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        descriptionLabel.text = "Provide two references to proceed with your application"
        
        self.reference1.setProperties(constraints: self.reference1Height,
                                      title: "Reference 1",
                                      tag: 101)
        
        self.reference2.setProperties(constraints: self.reference2Height,
                                      title: "Reference 2",
                                      tag: 102)

        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
    }
    
    private func saveReferenceDetail() {
        
        let param: [String: Any] = ["mode"          : "librate_reference",
                                    "reference_id1" : "1",
                                    "name1"         : self.reference1.nameView.getFieldValue(),
                                    "relation1"     : self.reference1.getRelationshipValue(),
                                    "phone1"        : self.reference1.mobileView.getFieldValue(),
                                    "email1"        : self.reference1.emailView.getFieldValue(),
                                    "address1"      : self.reference1.addressView.getFieldValue(),
                                    "pin1"          : self.reference1.pincodeView.getFieldValue(),
                                    "city_id1"      : self.reference1.getCityValue(),
                                    "reference_id2" : "2",
                                    "name2"         : self.reference2.nameView.getFieldValue(),
                                    "relation2"     : self.reference2.getRelationshipValue(),
                                    "phone2"        : self.reference2.mobileView.getFieldValue(),
                                    "email2"        : self.reference2.emailView.getFieldValue(),
                                    "address2"      : self.reference2.addressView.getFieldValue(),
                                    "pin2"          : self.reference2.pincodeView.getFieldValue(),
                                    "city_id2"      : self.reference2.getCityValue()]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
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
}

extension ReferenceVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if self.reference1.validateFieldData(), self.reference2.validateFieldData() {
            saveReferenceDetail()
        }
    }
}
