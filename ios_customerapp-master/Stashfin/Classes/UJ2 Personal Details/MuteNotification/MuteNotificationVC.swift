//
//  MuteNotificationVC.swift
//  Stashfin
//
//  Created by Mac New on 22/07/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class MuteNotificationVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var stackView: UIStackView!
    
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2DescLabel: UILabel!
    @IBOutlet weak var step3DescLabel: UILabel!
    @IBOutlet weak var step4DescLabel: UILabel!
    @IBOutlet weak var step5DescLabel: UILabel!
    
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var checkBoxButton: UIButton!
    
    private let muteNotificationFlag = StoredData.shared().getMuteNotificationStatus()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            //When user comes from User Journey
            header.setTitleWith(line1: muteNotificationFlag.title, showBack: true)
        }
        else if let header = CommonHandler.shared().headerHomeView {
            //When user comes from Profile
            header.setTitleWith(line1: muteNotificationFlag.title, showBack: true, showMenu: false, showRightMenu: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        
        self.view.backgroundColor = .white
        
        let attributedString = NSMutableAttributedString()
        
        if muteNotificationFlag == .no_mute {
            attributedString.append(NSAttributedString(string: "Repay your loan to mute notifications",
                                                       attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
            
            attributedString.append(NSAttributedString(string: "\n\n\nYou have an active loan from Stashfin. Repay your loan to be able to mute notifications from Stashfin",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
            
            
            descriptionLabel.isHidden = true
            checkBoxButton.isHidden = true
            
            for view in stackView.subviews {
                view.isHidden = true
            }
            stackView.isHidden = true

            buttonView.setProperties(nextBtnTitle: "Close", delegate: self)
        }
        else if muteNotificationFlag == .mute {
            attributedString.append(NSAttributedString(string: "Are you sure you want to mute notifications?",
                                                       attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
            
            attributedString.append(NSAttributedString(string: "\n\n\nBy muting notifications you will not receive:",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
            
            step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step2DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step3DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step4DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step5DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            
            step1DescLabel.text = "Text messages"
            step2DescLabel.text = "Emails"
            step3DescLabel.text = "IVR Calls"
            step4DescLabel.text = "Notification on App"
            step5DescLabel.text = "Offers for new loans"
            
            descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            descriptionLabel.text = "*Notifications will be automatically enabled when you take a loan from Stashfin."
            
            checkBoxButton.setCheckboxProperties(title: "I agree that I will not receive any notifications and communication from Stashfin")
            
            buttonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
        }
        else {
            attributedString.append(NSAttributedString(string: "Are you sure you want to enable notifications?",
                                                       attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(15)]))
            
            attributedString.append(NSAttributedString(string: "\n\n\nBy enabling notifications you will receive:",
                                                       attributes:[.font: CustomFont.shared().GETFONT_REGULAR(15)]))
            
            
            step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step2DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step3DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step4DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            step5DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
            
            step1DescLabel.text = "Text messages"
            step2DescLabel.text = "Emails"
            step3DescLabel.text = "IVR Calls"
            step4DescLabel.text = "Notification on App"
            step5DescLabel.text = "Offers for new loans"
            
            descriptionLabel.isHidden = true
            
            checkBoxButton.setCheckboxProperties(title: "I agree that I will receive notifications and communication from Stashfin")
            
            buttonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
        }
        
        headingLabel.attributedText = attributedString
    }
    
    @IBAction func checkBoxClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
    }
    
    private func submitService() {
        
        let param: [String: Any] = ["mode"                  : "update_notification_status",
                                    "notification_status"   : (StoredData.shared().loginDataModel?.mute_notification == true) ? 0 : 1]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            Webservices.shared().fetchLoginData() { isSuccess in
                self.navigationController?.popViewController(animated: true)
            }

        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension MuteNotificationVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if muteNotificationFlag == .no_mute {
            self.navigationController?.popViewController(animated: true)
        }
        else {
            if !checkBoxButton.isHidden && !checkBoxButton.isSelected {
                CommonAlert.shared().showAlert(message: "Please accept terms and conditions")
                return
            }
            
            submitService()
        }
    }
}
