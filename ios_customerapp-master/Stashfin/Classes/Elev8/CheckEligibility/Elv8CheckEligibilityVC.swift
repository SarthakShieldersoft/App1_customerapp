//
//  Elv8CheckEligibilityVC.swift
//  Stashfin
//
//  Created by Mac on 15/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class Elv8CheckEligibilityVC: UIViewController {

    @IBOutlet weak var bgImg: UIImageView!
    @IBOutlet weak var topIcon: UIImageView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var checkEligibilityBtn: NextButtonView!
    @IBOutlet weak var customTableView: Elv8CustomTableView!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView(){
        self.view.backgroundColor = Color.LIGHTER_GRAY
           
        bgImg.setCornerRadius(radius: 10)
        topIcon.image = UIImage(named: "bronze")
        
        headingLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        headingLabel.text = "Check your eligibility for the next loan in the Elev8 ladder"
        
        checkEligibilityBtn.setProperties(nextBtnTitle: "Check Your Eligibility", delegate: self)
           
        customTableView.setupList()
    }


}

extension Elv8CheckEligibilityVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let param: [String: Any] = ["mode" : "elv8_check_offer_eligibilty"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success" {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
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
