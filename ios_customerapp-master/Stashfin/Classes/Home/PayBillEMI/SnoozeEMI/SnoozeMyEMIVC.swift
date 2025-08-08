//
//  SnoozeMyEMIVC.swift
//  Stashfin
//
//  Created by Mac on 12/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class SnoozeMyEMIVC: UIViewController {
    
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var knowMoreButton: UIButton!
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var checkBoxButton: UIButton!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.SNOOZE_MY_EMI.rawValue
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(line1: "Snooze My EMI", showBack: true, showMenu: false)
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
        
        buttonView.setProperties(nextBtnTitle: "Proceed", delegate: self)
        
        knowMoreButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(16)
        knowMoreButton.setTitle("Know More", for: .normal)
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        
        headingLabel.text = "Snooze My EMI"
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(20)
        
        descriptionLabel.text = """
        "Snooze My EMI" allows you to pause your EMI payment for one month. Regular EMI payment will start from next month for the EMIs pending on your account. You also have to pay the interest of the snooze month along with the EMI of next month. When you avail the EMI Snooze option you extend your loan tenure by one month.
        
        * you will be changed a fee which is required to be paid at the time of availing this option.
        """
        
        checkBoxButton.setCheckboxProperties(title: "I agree to the terms and conditions of the 'Snooze My EMI' option")
    }
    
    @IBAction func checkBoxClicked(_ sender: Any) {
        checkBoxButton.isSelected = !checkBoxButton.isSelected
    }
    
    @IBAction func knowMoreButtonClicked(_ sender: Any) {
        let vc = WebPageVC()
        vc.setData(url: ServiceUrl.FAQ_LINK, urlType: .WEB_LINK)
        CommonHandler.shared().homeNavController.pushViewController(vc, animated: true)
    }
    
    private func agreeSnoozeEMIService() {
        
        let param: [String: Any] = ["mode"          : "agree_snooze_emi",
                                    "ip_address"    : CommonUtils.shared().getIPAddress(for: CommonUtils.Network.wifi)]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "ReasonForSnoozeVC", storyboardName: Storyboard.HOME), animated: true)
            
        }, failure: { (error, responseObj) in
            
            if let error = error {
                CommonAlert.shared().showAlert(message: error)
            }
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension SnoozeMyEMIVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        
        if !checkBoxButton.isSelected {
            CommonAlert.shared().showAlert(message: "Please accept terms and conditions")
            return
        }
        
        agreeSnoozeEMIService()
    }
}
