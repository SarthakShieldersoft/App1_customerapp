
//
//  CBProcessingFeesVC.swift
//  Stashfin
//
//  Created by Sanchit Walia on 15/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class CBProcessingFeesVC : UIViewController {
    
    @IBOutlet weak var descriptionLbl: UILabel!
    @IBOutlet weak var congratsLbl: UILabel!
    @IBOutlet weak var membershipFeeLabel: UILabel!
    @IBOutlet weak var whyPayMembership: UIButton!
    @IBOutlet weak var payNowBtn: NextButtonView!
    
    private var processingFee = "0"
    
    struct ProcessingFeeModel: Codable {
        let processing_fees: MetadataType?
    }

    override func viewDidLoad() {
        getCbProcessingFees()
        setProperties()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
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
    
    private func setProperties(){
        congratsLbl.text = "Congratulations!"
        congratsLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(26)
        
        descriptionLbl.text = "Pay a small membership fees to get the loan amount transferred to your Bank Account"
        descriptionLbl.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        payNowBtn.setProperties(nextBtnTitle: "Pay Now", delegate: self)
        
        whyPayMembership.setTitle("Why do I pay Membership Fees?", for: .normal)
        whyPayMembership.setUnderline()
    }
    
    private func getCbProcessingFees(){
        let param = ["mode" : "get_cb_processing_fee"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { [self] (header, responseObj) in

            if let dictionary = responseObj as? [String : Any] {

                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: ProcessingFeeModel.self) { data in
                    
                    if let fee = data.processing_fees?.get() {
                        processingFee = fee
                        
                        let attributedText = NSMutableAttributedString()
                        attributedText.append(NSAttributedString(string: processingFee.formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_BOLD(26)]))
                        attributedText.append(NSAttributedString(string: "\n\nMembership Fees" , attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
                        membershipFeeLabel.attributedText = attributedText
                        membershipFeeLabel.textAlignment = .center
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
    
    @IBAction func whyPayMembershipAction(_ sender: Any) {
        let bulletIcon = UIImage(named: "bullet")
        let base64String1 = bulletIcon?.base64() ?? ""
        let msg = """
        <html>
                    <body>
                        <h2 style="text-align:center;color:\(Color.DARK_RED_HEX)"><br>Membership Fees</h2>
                        <p>
                          Stashfin Credit Builder Program is designed to help our customers build or improve their credit score with a small Membership Fees.
                        </p>
                        <h3><u>Benefits</u></h3>
                        <p style="position: absolute;">
                            <img style="position: relative;" width=12 height=12 src='\(base64String1)'>&nbsp;&nbsp;Free Credit report on your Stashfin App 3 times a year
                            <br><br>
                            <img width=12 height=12 src='\(base64String1)'>&nbsp;&nbsp;Get instant 100 Stashcash on timely payment on loan
                            <br><br>
                            <img width=12 height=12 src='\(base64String1)'>&nbsp;&nbsp;You will be eligible for Stashfin Credit Line
                        </p>
                    </body>
                </html>
        """
         
        let textPopupView: CustomPopupView = .fromNib()
        textPopupView.setLayout(width: view.frame.size.width, height: view.frame.size.height)
        textPopupView.setProperties(title: "", message: msg, showCloseButton: true, showNextButton: false)
        self.view.addSubview(textPopupView)
        textPopupView.showPopup()
    }
}

extension CBProcessingFeesVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let param: [String: String] = ["mode"   : "payBillEmi",
                                       "amount" : processingFee,
                                       "flag"   : "13"]
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .CB_FEE_PAYMENT)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}

