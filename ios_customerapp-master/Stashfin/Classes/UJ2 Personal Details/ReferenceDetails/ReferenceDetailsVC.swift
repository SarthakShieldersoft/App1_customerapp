//
//  ReferenceDetailsVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/07/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ReferenceDetailsVC: UIViewController {
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var declarationLbl: UILabel!
    
    @IBOutlet weak var reference1: ArmyReferenceView!
    @IBOutlet weak var reference2: ArmyReferenceView!
    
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
    
    private func matchMobileNumbers() ->  Bool {
        if reference1.mobileView.getFieldValue() == reference2.mobileView.getFieldValue() {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_SAME_MOBILE_NUMBER)
            return false
        }
        else {
            return true
        }
    }

    private func setupView() {
    
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(25)
        headingLabel.textColor = Color.DARK_BLUE
        headingLabel.text = "Please share details for 2 reference"  //SA-3708
        
        self.reference1.setProperties(relationShipArray: StoredData.shared().relationshipDropDownArray(),
                                      title: "Relative",
                                      tag: 101)
        
        self.reference2.setProperties(relationShipArray: StoredData.shared().relationship2DropDownArray(),
                                      title: "Friend / Relative",
                                      tag: 102)
        
        declarationLbl.text = "Your Provided References may be contacted for verification of your Loan application or in case you are not reachable for repayment of your dues"
        declarationLbl.textColor = UIColor.gray
        declarationLbl.font = CustomFont.shared().GETFONT_REGULAR(17)

        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
    }
    
    private func saveReferenceDetail() {
        
        var param: [String: Any] = ["mode"          : "ele8_references",
                                    "reference_id1" : "1",
                                    "name1"         : self.reference1.nameView.getFieldValue(),
                                    "relation1"     : self.reference1.getRelationshipValue(),
                                    "phone1"        : self.reference1.mobileView.getFieldValue(),
                                    "reference_id2" : "2",
                                    "name2"         : self.reference2.nameView.getFieldValue(),
                                    "relation2"     : self.reference2.getRelationshipValue(),
                                    "phone2"        : self.reference2.mobileView.getFieldValue()]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        let metaData: [String : Any] = ["reference_name"        : self.reference1.nameView.getCopyPasteFlag(),
                                        "contact"               : self.reference1.mobileView.getCopyPasteFlag(),
                                        "reference_name_friend" : self.reference2.nameView.getCopyPasteFlag(),
                                        "contact_friend"        : self.reference2.mobileView.getCopyPasteFlag()]

        param["meta_data"] = CommonUtils.shared().JSONToString(jsonObject: metaData)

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
extension ReferenceDetailsVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if self.reference1.validateFieldData(), self.reference2.validateFieldData() , self.matchMobileNumbers() {
            saveReferenceDetail()
        }
    }
}

