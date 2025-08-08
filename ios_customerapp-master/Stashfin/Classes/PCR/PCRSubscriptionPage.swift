//
//  PCRSubscriptionPage.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 15/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class PCRSubscriptionPage: UIViewController {
    
    @IBOutlet weak var secondaryStackView: UIStackView!
    @IBOutlet weak var knowMoreBtn: UIButton!
    @IBOutlet weak var savePaymentLbl: UILabel!
    @IBOutlet weak var creditFetchLbl: UILabel!
    @IBOutlet weak var creditFetchCard: UIView!
    @IBOutlet weak var mainStackView: UIStackView!
        
    override func viewDidLoad() {
        setupView()
        fetchSubscriptions()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        //need to verify when user is from journey
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, showRightMenu: true, isTransparentHeader: true)
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView(){
        creditFetchCard.setShadow()
        creditFetchCard.layer.cornerRadius = 10
        creditFetchCard.backgroundColor = Color.PCR_CARD_YELLOW
        
        creditFetchLbl.text = "Your credit report will be fetched using the mobile number registered with Stashfin."
        creditFetchLbl.textColor = UIColor.darkGray
        creditFetchLbl.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        savePaymentLbl.text = "To save on payment gateway charges please select Card, Wallet or UPI as the mode of payment."
        savePaymentLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        knowMoreBtn.setTitle("Know More About Credit Report", for: .normal)
        knowMoreBtn.setUnderline(color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(17))
        knowMoreBtn.titleLabel?.textAlignment = .center
        
        if let pcrActiveSubscriber = StoredData.shared().loginDataModel?.pcr_active_subscriber {
            knowMoreBtn.isHidden = !pcrActiveSubscriber
        }
    }
    
    @IBAction func onPressKnowMore(_ sender: Any) {
        // Go to intro Page
        CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRIntroVC", storyboardName: Storyboard.PCR), animated: true)
    }
    
    private func fetchSubscriptions(){
        let param = ["mode" : "pcr_subscription_plans"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                CommonUtils.shared().JSONtoModel(jsonObject: dictionary, type: SubscriptionModel.self) { data in
                    
                    if let status = data.status, status == "success", let plans = data.plan {
                        for plan in plans {
                            let obj = PCRSubscriptionCard()
                            obj.setProperties(data: plan, delegate: self)
                            self.secondaryStackView.addArrangedSubview(obj)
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
}

extension PCRSubscriptionPage: PCRSubCardDelegate {
    func payButtonAction(discountPrice: String?, planID: String?) {
        let param: [String: String] = ["mode"   : "payBillEmi",
                                       "amount" : discountPrice ?? "",
                                       "flag"   : "26",
                                       "bills"  : planID ?? ""]
        
        Webservices.shared().callPayBillEMIForPayment(param: param) { url in
            let vc = WebPageVC()
            vc.setData(url: url, urlType: .PCR_PAYMENT)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}
