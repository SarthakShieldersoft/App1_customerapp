//
//  SFAddFundsVC.swift
//  Stashfin
//
//  Created by Mac New on 30/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class SFAddFundsVC: UIViewController {
    
    @IBOutlet weak var verticalCardView: VerticalCardView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var tandcButton: UIButton!
    @IBOutlet weak var amountView: CustomTextFieldView!
    @IBOutlet weak var amountLimitLabel: UILabel!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "add funds to your card", showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
        }
        
        CommonHandler.shared().showFloatingButton()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        
        CommonHandler.shared().showFloatingButton()
    }
    
    private func setupView() {
        
        verticalCardView.setProperties(cardBalance: StoredData.shared().balanceOnCard, model: StoredData.shared().cardDataModel?.cards?.virtual, cardType: .Virtual)

        amountView.setProperties(placeHolder: "enter amount", type: .AmountNumber, delegate: self)
        amountView.setFieldTitle(title: "")

        if let limit = StoredData.shared().cardDataModel?.card_details?.self_funding_limit {
            amountLimitLabel.text = "you can add up to \("\(limit)".formatCurrency)"
            amountLimitLabel.font = CustomFont.shared().GETFONT_REGULAR(13)
        }
        
        tandcButton.setTitle("by proceeding, you agree to our terms & conditions", for: .normal)
        tandcButton.setUnderline(color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(12))

        buttonView.setProperties(nextBtnTitle: "add funds", delegate: self, isEnabled: StoredData.shared().isCardAssignedAndRegisteredForSelfFunding())
    }
    
    @IBAction func tandcButtonAction(_ sender: UIButton) {
        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.MAIN_WEB_URL + "terms-and-conditions", urlType: .WEB_LINK)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    
    private func checkLocEligibility() {
        
        let param: [String: String] = ["mode" : "checkLocEligibility"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    self.payBillService()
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
    
    private func payBillService() {
        
        let param: [String: String] = ["mode"   : "payBillEmi",
                                       "amount" : amountView.getFieldValue(),
                                       "flag"   : "19"]
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .SELF_FUND, selfFundAmount: self.amountView.getFieldValue())
            CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
        }
    }
}

extension SFAddFundsVC: CustomTFViewDelegate {
    
    func validateFields() {
        
    }
    
    func textFieldEditing(text: String, tag: Int) -> Bool {

        if let amountEntered = Double(text), let limit = StoredData.shared().cardDataModel?.card_details?.self_funding_limit {
            return amountEntered <= limit
        }
        return true
    }
}

extension SFAddFundsVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        let amountEntered = Double(amountView.getFieldValue())

        if amountView.getFieldValue().isEmpty {
            CommonAlert.shared().showAlert(message: ToastMessages.ENTER_AMOUNT)
        }
        else if (amountEntered ?? 0) < 1.0 {
            CommonAlert.shared().showAlert(message: ToastMessages.INVALID_AMOUNT)
        }
        else {
            checkLocEligibility()
        }
    }
}

