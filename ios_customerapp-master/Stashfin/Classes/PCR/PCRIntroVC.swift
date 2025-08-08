//
//  PCRIntroVC.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 20/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class PCRIntroVC: UIViewController {
    
    @IBOutlet weak var getReportBtn: NextButtonView!
    @IBOutlet weak var mainStackView: UIStackView!
    @IBOutlet weak var secondaryStackView: UIStackView!
    @IBOutlet weak var headingLbl: UILabel!
    
    override func viewDidLoad() {
        setProperties()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, isTransparentHeader: true)
        }
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setProperties(){
        headingLbl.text = "What's in your Credit Report?"
        headingLbl.textColor = Color.DARK_BLUE
        headingLbl.font = CustomFont.shared().GETFONT_BOLD(25)
        
        for intro in getIntroArray() {
            let view: SFLocIntroView = .fromNib()
            let attributedText = NSMutableAttributedString()
            attributedText.append(NSAttributedString(string: "\(intro.heading)\n", attributes: [.foregroundColor: Color.DARK_BLUE, .font: CustomFont.shared().GETFONT_SEMI_BOLD(18)]))
            attributedText.append(NSAttributedString(string: "\(intro.description)", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15)]))
            view.setProperties(iconName: intro.icon, text: attributedText, hideSeperator: true)
            secondaryStackView.addArrangedSubview(view)
        }
        
        getReportBtn.setProperties(nextBtnTitle: "Get Report", delegate: self)
    }
    
    private func getIntroArray() -> [PCRRowIntroModel] {
        
        var array = [PCRRowIntroModel]()
        
        array.append(PCRRowIntroModel(icon: "pcr_i1", heading: "Credit Score and Summary", description: "An overview of your credit health,\ncreditworthiness and credit utilization."))
        array.append(PCRRowIntroModel(icon: "pcr_i2", heading: "Account Information", description: "Displays previous lenders and loan related\ndetails with them."))
        array.append(PCRRowIntroModel(icon: "pcr_i3", heading: "Enquiry Information", description: "Provides details of all the enquiries made\nby the lenders."))
        array.append(PCRRowIntroModel(icon: "pcr_i4", heading: "Employment Section", description: "An overview of your job profile and\nfinancials as reported by lenders."))
        array.append(PCRRowIntroModel(icon: "pcr_i5", heading: "Personal Information", description: "Includes your personal information and\nrelated identification details."))
        return array
    }
}

extension PCRIntroVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "PCRSubscriptionPage", storyboardName: Storyboard.PCR), animated: true)
    }
}
