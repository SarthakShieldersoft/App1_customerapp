//
//  Elv8BaseVC.swift
//  Stashfin
//
//  Created by Mac on 22/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class Elv8BaseVC: UIViewController {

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

    private func setupView() {
        self.view.backgroundColor = Color.LIGHTER_GRAY

        Webservices.shared().callElv8HomeDashboardMode { isSuccess in
            
            var vcIdentifier: String!
            var storyboard: String!

            if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.READY_DISBURSAL_PLAN || StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.APPROVED_PLAN {
                vcIdentifier = "Elv8CongratsVC"
                storyboard = Storyboard.ELEV8
            }
            else if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.PAY_NOW {
                vcIdentifier = "Elv8PayNowVC"
                storyboard = Storyboard.ELEV8
            }
            else if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.CHECK_ELIGIBILITY {
                vcIdentifier = "Elv8CheckEligibilityVC"
                storyboard = Storyboard.ELEV8
            }
            else if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.SELECT_PLAN {
                vcIdentifier = "Elv8LoanSelection"
                storyboard = Storyboard.ELEV8
            }
            else if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.APPLY_NOW {
                vcIdentifier = "Elv8RepeatPlanVC"
                storyboard = Storyboard.ELEV8
            }
            else if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.REJECT {
                vcIdentifier = "RejectVC"
                storyboard = Storyboard.USERJ1
            }
            else {
                vcIdentifier = "Elv8CheckEligibilityVC"
                storyboard = Storyboard.ELEV8
            }
            
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: vcIdentifier, storyboardName: storyboard), animated: false)
        }
    }
    
}
