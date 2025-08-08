//
//  RFDHoldVC.swift
//  Stashfin
//
//  Created by Mac on 09/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit


class RFDHoldVC: UIViewController {
    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
        
        fetchRFDData()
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

    private func fetchRFDData() {
        
        let param: [String: String] = ["mode" : "get_rfd_data"]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any] {
                if let description = dictionary["description"] as? String, !description.isEmpty {
                    self.setDescription(str: description.replacingOccurrences(of: "\\n", with: "\n"))
                }
            }
            
        }, failure: { (error, responseObj) in
                        
        }, noNetwork: { (noNetwork) in
            
        })
    }
    
    private func setDescription(str: String) {
        descriptionLabel.attributedText = NSMutableAttributedString(string: str, attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)])
    }
    
    private func setupView() {
        logoImageView.image = UIImage(named: "thankyou_round")
        
        headingLabel.font = CustomFont.shared().GETFONT_BOLD(26)
        headingLabel.text = "Thank You!"
        headingLabel.textColor = Color.DARK_BLUE

        setDescription(str: "We sincerely thank you for providing us with your details.\n\nYour application has been successfully submitted and is under review. Please allow us 48–72 hours to notify you about the status of your application. We will send you a notification on the Stashfin App.")
    }
}

