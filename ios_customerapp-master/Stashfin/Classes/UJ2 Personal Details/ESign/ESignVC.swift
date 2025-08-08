//
//  ESignVC.swift
//  Stashfin
//
//  Created by Mac on 12/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ESignVC: UIViewController {
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    @IBOutlet weak var step1Label: UILabel!
    @IBOutlet weak var step1DescLabel: UILabel!
    @IBOutlet weak var step2Label: UILabel!
    @IBOutlet weak var step2DescLabel: UILabel!
    @IBOutlet weak var step3Label: UILabel!
    @IBOutlet weak var step3DescLabel: UILabel!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.SIGNATURE_PAGE.rawValue
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Electronic Signature", uppercasedTitle: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func setupView() {
        headingLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        headingLabel.text = "Credit Facility Application Form"
        
        descriptionLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        descriptionLabel.text = """
        Please follow the steps below to E-sign (Electronic signature is a way to give consent or approval on electronic document) your Credit Facility Application Form
        
        """
        
        step1Label.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        step2Label.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        step3Label.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        step1DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step2DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)
        step3DescLabel.font = CustomFont.shared().GETFONT_REGULAR(15)

        step1Label.text = "Step 1"
        step2Label.text = "Step 2"
        step3Label.text = "Step 3"
        step1DescLabel.text = "Click on E-Sign button"
        step2DescLabel.text = "Enter OTP"
        step3DescLabel.text = "And it's Done!"

        buttonView.setProperties(nextBtnTitle: "E-Sign", delegate: self)
    }
    
    private func startESign() {
        let param: [String: Any] = ["mode" : "esign_url"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let status = dictionary["status"] as? String, status.lowercased() == "success", let url = dictionary["esignurl"] as? String {
                    let vc = WebPageVC()
                    vc.setData(url: url, urlType: .ESIGN)
                    CommonHandler.shared().loginNavController.pushViewController(vc, animated: true)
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
}

extension ESignVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        startESign()
    }
}

