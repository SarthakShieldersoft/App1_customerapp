//
//  LoyaltyPopOverVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 12/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol LoyaltyPopOverVCDelegate {
    func didTapOnCancel(tag :Int)
}


class LoyaltyPopOverVC: UIViewController {
    
    private var delegate: LoyaltyPopOverVCDelegate?
    
    @IBOutlet weak var titleLbl : UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
    }
    
    @IBAction func cancelButtonAction(sender : UIButton){
        self.dismiss(animated: true, completion: nil)
    }
    
    func setData(delegate : LoyaltyPopOverVCDelegate? , title : String? , width: CGFloat? = 200 , height : CGFloat? = 50){
        titleLbl.text = title
        self.preferredContentSize = CGSize(width: width!, height: height!)
        self.modalPresentationStyle = .popover
    }
    
    func setDataForTransaction(title : String ,width: CGFloat? = 200 , height : CGFloat? = 50){
        titleLbl.textColor = UIColor.white
        self.view.backgroundColor = UIColor.black
        titleLbl.text = title
        self.preferredContentSize = CGSize(width: width!, height: height!)
        self.modalPresentationStyle = .popover
    }
}
