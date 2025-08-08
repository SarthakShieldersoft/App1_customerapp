//
//  CBLowCreditScoreVC.swift
//  Stashfin
//
//  Created by Satyam Sheel on 18/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class CBLowCreditScoreVC : UIViewController{
    
    @IBOutlet weak var label1: UILabel!
    @IBOutlet weak var knowMoreBtn: NextButtonView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpView()
        
        fetchGetCreditReject()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setUpView(){
        
        let attributedText = NSMutableAttributedString()
        
        attributedText.append(NSMutableAttributedString(string: "Low Credit Score!\n\n", attributes: [.font : CustomFont.shared().GETFONT_BOLD(27)]))
        attributedText.append(NSMutableAttributedString(string: "Your current credit score make it difficult for us to lend you the amount you are looking for.\n\n\n", attributes: [.font : CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        attributedText.append(NSMutableAttributedString(string: "But there is good news, we can help!\n\n", attributes: [.font : CustomFont.shared().GETFONT_BOLD(22), .foregroundColor: Color.DARK_GREEN]))
        attributedText.append(NSMutableAttributedString(string: "Build your credit score with\nStashfin Credit Builder", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(25)]))
        
        label1.attributedText = attributedText

        knowMoreBtn.setProperties(nextBtnTitle: "Know More", delegate: self)
    }
    
    private func fetchGetCreditReject(){
        
        let param = ["mode" : "get_credit_reject"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in

        })
    }
}

extension CBLowCreditScoreVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "CBCreditIntroVC", storyboardName: "CreditBuilder") as! CBCreditIntroVC
        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
    }
}
