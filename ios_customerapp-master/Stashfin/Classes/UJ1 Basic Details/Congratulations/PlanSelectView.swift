//
//  PlanSelectView.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 02/09/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class PlanSelectView : UIView{
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var amountLbl: UILabel!
    @IBOutlet weak var nextButton: NextButtonView!
    @IBOutlet weak var emiLbl: UILabel!
    @IBOutlet weak var tenureLbl: UILabel!
    @IBOutlet weak var subView: UIView!
    private var details: PlanListModel?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PlanSelectView", owner: self, options: nil)
        containerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(plandetails: PlanListModel){
        details = plandetails
        
        subView.setCornerRadius(radius: 10)
        subView.setShadow()
        
        amountLbl.text = "\(plandetails.amount?.get() ?? "0")".formatCurrency
        amountLbl.textColor = Color.DARK_BLUE
        amountLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(35)
        
        if let emi = plandetails.emi_amount?.get() {
            let attributed = NSMutableAttributedString()
            attributed.append(NSMutableAttributedString(string: "EMI\n", attributes: [.font: CustomFont.shared().GETFONT_BOLD(20), .foregroundColor: UIColor.gray]))
            attributed.append(NSMutableAttributedString(string: "\(emi.formatCurrency) (approx)" , attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20), .foregroundColor: Color.DARK_BLUE]))
            emiLbl.attributedText = attributed
        }
                
        if let tenure = plandetails.tenure {
            let attributed = NSMutableAttributedString()
            attributed.append(NSMutableAttributedString(string: "Tenure\n", attributes: [.font: CustomFont.shared().GETFONT_BOLD(20), .foregroundColor: UIColor.gray]))
            attributed.append(NSMutableAttributedString(string: "\(tenure) months" , attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20), .foregroundColor: Color.DARK_BLUE]))
            tenureLbl.attributedText = attributed
            tenureLbl.textAlignment = .right
        }
        
        nextButton.setProperties(nextBtnTitle: plandetails.action_title ?? "", delegate: self)
    }
}

extension PlanSelectView : NextButtonDelegate{
    func nextButtonAction(tag: Int) {
        
        StoredData.shared().setProductID(id: details?.product_id)
        
        var param: [String: Any] = ["mode" : "congratulation_submitted"]
        
        if let productID = StoredData.shared().productID {
            param["product_id"] = productID
        }
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_1_btn_congrats")

                    CommonHandler.shared().navigateToScreen(id: page)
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
 Response =======>>>> {"message":"Success","status":"success","customer_id":"58903247","landing_page":"basic_details_2","stasheasy_site":"https:\/\/dev.stashfin.com\/","redirect_url":"https:\/\/dev.stashfin.com\/","city_name":"Delhi","state_name":"Delhi NCR","pincode":null}
 
 Response =======>>>> {"message":"Success","status":"success","customer_id":"58904103","landing_page":"el_dashboard","stasheasy_site":"https:\/\/dev.stashfin.com\/","redirect_url":"https:\/\/dev.stashfin.com\/","cust_type":"elev8"}
 
 Old Response =======>>>> {"message":"Success","status":"success","customer_id":"58903036","landing_page":"bankstatement_salary","skip":0,"redirect_url":"https:\/\/dev.stashfin.com\/","help_video_link":"nGBbZG0IASU","stasheasy_site":"https:\/\/dev.stashfin.com\/"}
 */
