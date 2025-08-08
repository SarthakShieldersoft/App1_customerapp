//
//  PaymentFailVC.swift
//  Stashfin
//
//  Created by Mac on 13/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PaymentFailVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        headingLabel.text = "Payment Failed"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        descriptionLabel.text = """
        Your payment for the "Snooze My EMI" fees has failed. Please retry.
        """
        
        buttonView.setProperties(nextBtnTitle: "Try Again", delegate: self)
    }
}

extension PaymentFailVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        if let vc = CommonUtils.shared().getSpecificVC(targetClass: PayToSnoozeVC.self, navController: CommonHandler.shared().homeNavController) {
           CommonHandler.shared().homeNavController.popToViewController(vc, animated: true)
        }
    }
}
