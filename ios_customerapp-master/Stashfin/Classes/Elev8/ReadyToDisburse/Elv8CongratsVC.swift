//
//  Elv8CongratsVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 03/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class Elv8CongratsVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    @IBOutlet weak var approvedAmt: UILabel!
    @IBOutlet weak var approvedAmtLbl: UILabel!
    @IBOutlet weak var numberOfEMIs: UILabel!
    
    @IBOutlet weak var repayableAmtLbl: UILabel!
    @IBOutlet weak var repayableAmt: UILabel!
    @IBOutlet weak var numberOfEMIsLbl: UILabel!
    
    @IBOutlet weak var bottomLbl: UILabel!
    
    @IBOutlet weak var creditReportBGView: UIView!
    @IBOutlet weak var creditReportLbl: UILabel!
    @IBOutlet weak var creditReportButtonView: NextButtonView!

    private var textPopupView: CustomPopupView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupView()
        setLimits()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "")
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(24)
        headingLabel.text = "Congratulations!"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        bottomLbl.font = CustomFont.shared().GETFONT_ITALIC(13)
        bottomLbl.textColor = .gray
        
        approvedAmt.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        numberOfEMIs.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        repayableAmt.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
        
        approvedAmtLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        numberOfEMIsLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        repayableAmtLbl.font = CustomFont.shared().GETFONT_REGULAR(13)
        
        approvedAmtLbl.text = "Approved Amount"
        numberOfEMIsLbl.text = "Number of EMIs"
        
        creditReportLbl.font = CustomFont.shared().GETFONT_REGULAR(17)

        creditReportButtonView.isHidden = true
        creditReportBGView.isHidden = true
        
        if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.READY_DISBURSAL_PLAN {
            repayableAmtLbl.text = "Repayable Amount"
            descriptionLabel.text = "Your documents have been approved. You will be notified when the money is disbursed into your account"
            bottomLbl.text = "It can take up to 72 hours for the funds to reflect to your Bank account"
            
            if StoredData.shared().loginDataModel?.pcr_active_subscriber == true {
                creditReportLbl.text = "We have also fetched your credit report"
                creditReportButtonView.isHidden = false
                creditReportBGView.isHidden = false

                creditReportButtonView.setProperties(nextBtnTitle: "Download Credit Report", delegate: self)
                creditReportButtonView.updateWidthConstraint(multiplier: 0.7)
            }
            
            showPopup()
        }
        else if StoredData.shared().elv8DataModel?.dashboard_display_page == Elv8DashboardDisplayPage.APPROVED_PLAN {
            repayableAmtLbl.text = "Total Payable Amount"
            descriptionLabel.text = "Your loan application has been approved, pending document verification"
            bottomLbl.text = "*Process of KYC document verification may take 1-2 working days. You will be notified in case we find any issue in the documents that you have shared."
        }
    }
    
    private func setLimits() {
        
        if let data = StoredData.shared().elv8DataModel {
            if let amount = data.approvedAmountElevate {
                self.approvedAmt.text = amount.formatCurrency
            }
            
            var approvedTenure = 0
            if let ate = data.approvedTenureElevate, let aTenure = Int(ate) {
                approvedTenure = aTenure
            }
            
            var emis = approvedTenure

            if let ete = data.emiTenureElevate, let eTenure = Int(ete), eTenure > 0 {
                emis = Int(approvedTenure / eTenure)
            }
            
            self.numberOfEMIs.text = "\(emis) EMI"
            
            if let amount = data.rePayableAmount {
                self.repayableAmt.text = "\(amount)".formatCurrency
            }
        }
    }
    
    private func showPopup() {
        if self.textPopupView == nil
        {
            var msg = ""
            
            if let data = StoredData.shared().elv8DataModel {
                let name = CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.customer_name)
                                                                   
                if data.approve_above_hours == true {
                    msg = "<html><body>Dear \(name),<br><br>Due to a technical error on our side, We were not able to disburse your loan. We are working actively on this and will disburse your loan at the earliest.<br><br>Rest be assured that your EMI will start only after successful disbursement.<br><br>We regret the inconvenience caused to you.</body></html>"
                }
                else {
                    var loanAmount = ""
                    if let amount = data.approvedAmountElevate {
                        loanAmount = amount.formatCurrency
                    }
                    
                    msg = "<html><body>Dear \(name),<br><br>Your loan amount of \(loanAmount) is ready for disbursal and will be disbursed to your bank account within 72 hours.<br><br>We appreciate your patience.</body></html>"
                }
            }
            
            self.textPopupView = .fromNib()
            self.textPopupView.setLayout(width: self.view.frame.size.width, height: self.view.frame.size.height)
            self.textPopupView.setProperties(title: "Congratulations!", message: msg, nextButtonTitle: "OK")
            self.view.addSubview(self.textPopupView)
        }
        
        self.textPopupView.showPopup()
    }
}

extension Elv8CongratsVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRScoreVC", storyboardName: Storyboard.PCR), animated: true)
    }
}
