//
//  PaymentSuccessVC.swift
//  Stashfin
//
//  Created by Mac on 13/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PaymentSuccessVC: UIViewController {
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var newEMIDate: String!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        //on payment success - refresh login data to hide snooze my emi option
        Webservices.shared().fetchLoginData(showLoader: false, allowOfflineAlert: false) { isSuccess in }
    }
    
    func setData(date: String) {
        newEMIDate = date
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        headingLabel.text = "Payment Received"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        descriptionLabel.text = """
        We have received payment for the "Snooze My EMI" fees. Your next EMI has been postponed to \(newEMIDate ?? "").
        """
        
        buttonView.setProperties(nextBtnTitle: "Go To Dashboard", delegate: self)
    }
}

extension PaymentSuccessVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if let menuVC = CommonHandler.shared().leftMenuVC as? MenuVC {
            menuVC.moveToHomeVC()
        }
    }
}
