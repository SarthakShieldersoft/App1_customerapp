//
//  CongratulationVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

struct PlanListModel: Codable {
    let product_id: Int?
    let amount: MetadataType?
    let action_title: String?
    let journey_switch: String?
    let emi_amount: MetadataType?
    let tenure: Int?
}

class CongratulationVC: UIViewController {
    @IBOutlet weak var mainStackVw: UIStackView!
    @IBOutlet weak var topLbl: UILabel!
    
    private var listOfPlans = [PlanListModel]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        getLOCLimit()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        let attributedString = NSMutableAttributedString()
        attributedString.append(NSMutableAttributedString(string: "Awesome!\n\n", attributes: [.font: CustomFont.shared().GETFONT_BOLD(35), .foregroundColor: Color.DARK_BLUE]))
        
        attributedString.append(NSMutableAttributedString(string: "You are doing great so far!\n\n", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(25), .foregroundColor: UIColor.darkGray]))

        attributedString.append(NSMutableAttributedString(string: "You may be eligible for a credit limit up to", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(25), .foregroundColor: UIColor.gray]))
        
        topLbl.textAlignment = .center
        topLbl.attributedText = attributedString
        
        CommonHandler.shared().logFBAndAnalyticsEvent(eventName: "libr8_1_view_congrats")
    }
    
    private func setDynamicComponents(){

        for rowdata in listOfPlans{
            let plansobj = PlanSelectView()
            plansobj.setProperties(plandetails: rowdata)
            mainStackVw.addArrangedSubview(plansobj)
        }
    }
    
    private func setViewForPersonalLoanJourney(){
        
        let fullAttributedString = NSMutableAttributedString()

        fullAttributedString.append(NSAttributedString(string: "\n\nYou are eligible for a credit limit up to ₹5,00,000 pending banking and other application check \n\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(18)]))

        fullAttributedString.append(NSAttributedString(string: "Complete your application to get access to your funds instantly!", attributes:[.font: CustomFont.shared().GETFONT_REGULAR(18)]))

        topLbl.attributedText = fullAttributedString
    }
    
    private func getLOCLimit() {
        
        let param: [String: Any] = ["mode" : "get_loc_limit"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    
                    if let is_pl = dictionary["is_pl"] as? Bool, is_pl == true {
                        self.setViewForPersonalLoanJourney()
                    }
                    else{
                        if let list = dictionary["product_data"] as? [[String : Any]] {
                            CommonUtils.shared().JSONtoModel(jsonObject: list, type: [PlanListModel].self) { data in
                                self.listOfPlans = data
                            }
                        }
                        
                        self.setDynamicComponents()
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


