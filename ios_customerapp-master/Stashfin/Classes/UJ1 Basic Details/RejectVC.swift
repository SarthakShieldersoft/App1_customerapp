//
//  RejectVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit
import Lottie

class RejectVC: UIViewController {
    
    @IBOutlet weak var animationView: LottieAnimationView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel2: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var creditReportButtonView: NextButtonView!

    private var landingPage: String!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Home")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.REJECT.rawValue
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        staticLabel1.textColor = Color.DARK_BLUE
        staticLabel1.font = CustomFont.shared().GETFONT_BOLD(20)
        staticLabel2.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        if landingPage == LandingPage.BASIC_REJECT {
            staticLabel1.text = "Application Status"
            staticLabel2.text = "We regret to inform you that your application doesn't meet our eligibility criteria. You may recheck your eligibility after \(FirebaseRemoteConfigManager.sharedInstance.string(forKey: .next_loan_days)) days."
            
            imageView.image = UIImage(named: "application_status")
            animationView.isHidden = true
        }
        else {
            staticLabel1.text = "You are waitlisted!"
            staticLabel2.text = "Your application is under review and we will notify you soon about the progress."
            
            waitListAnimation()
            imageView.isHidden = true
        }

        if let rejectEligible = StoredData.shared().loginDataModel?.reject_eligible, rejectEligible == true {
            self.buttonView.setProperties(nextBtnTitle: "Check Your Eligibility Again", delegate: self, tag: 1001)
            self.buttonView.updateWidthConstraint(multiplier: 0.7)
        }
        else {
            self.buttonView.isHidden = true
        }
        
        if CommonHandler.shared().checkPCREnabled() {
            self.creditReportButtonView.setProperties(nextBtnTitle: "Check Your Credit Report", buttonBGColor: !self.buttonView.isHidden ? Color.MILD_GREEN : Color.DARK_RED, delegate: self, tag: 1002)
            self.creditReportButtonView.updateWidthConstraint(multiplier: 0.7)
        }
        else {
            self.creditReportButtonView.isHidden = true
        }
        
        CommonHandler.shared().addDraggableHelpButtonWith(pageName: .reject)
    }
    
    func setData(landingPage: String) {
        self.landingPage = landingPage
    }
    
    private func waitListAnimation() {
        animationView.animateImage(name: "reject_waitlist", playMode: .loop, completion: nil)
        animationView.contentMode = .scaleAspectFit
    }
}

extension RejectVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        if tag == 1001 {
            let param = ["mode" : "check_product_eligibility"]
            
            Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
                
                if let dictionary = responseObj as? [String : Any] {
                    if let status = dictionary["status"] as? String, status.lowercased() == "success", let page = dictionary["landing_page"] as? String {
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
        else if tag == 1002 {
            if StoredData.shared().loginDataModel?.pcr_active_subscriber == true {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
            }
            else {
                CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRIntroVC", storyboardName: Storyboard.PCR), animated: true)
            }
        }
    }
}

