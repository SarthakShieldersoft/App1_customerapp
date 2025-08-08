//
//  RedeemVoucherVC.swift
//  Stashfin
//
//  Created by Mac New on 08/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RedeemVoucherVC: UIViewController {
    
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var pointsBGView: UIView!
    @IBOutlet weak var headerTitleLabel: UILabel!
    @IBOutlet weak var totalPointsLabel: UILabel!
    
    @IBOutlet weak var cardBGView: UIView!
    @IBOutlet weak var imageBanner: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var areYouSureLabel: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    
    private var totalPointsText: NSAttributedString!
    private var model: ChooseVoucherVC.VoucherModel!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        setupView()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    func setProperties(totalPointsText: NSAttributedString, model: ChooseVoucherVC.VoucherModel) {
        self.totalPointsText = totalPointsText
        self.model = model
    }
    
    private func setupView() {
        
        self.view.backgroundColor = Color.LIGHTER_GRAY
        self.headerView.backgroundColor = Color.DARK_RED
        
        headerTitleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        headerTitleLabel.text = "Choose the Voucher"
        
        pointsBGView.setCornerRadius(radius: 15)
        
        cardBGView.backgroundColor = Color.LIGHT_GRAY
        cardBGView.setCornerRadius(radius: 15)
        imageBanner.setCornerRadius(radius: 15)
        
        if let url = model.image_path {
            imageBanner.sd_setImage(with: URL(string: url))
        }
        
        areYouSureLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        areYouSureLabel.text = "Are you sure you want to redeem your points against this voucher?"
        
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        if let amount = model.amount {
            titleLabel.text = "\(amount)"
        }
        
        buttonView.setProperties(nextBtnTitle: "Continue", delegate: self)
        
        totalPointsLabel.attributedText = totalPointsText
    }
    
    private func confirmVoucherService() {

        let param: [String: Any] = ["mode"  : "confirmVoucher",
                                    "id"    : CommonUtils.shared().getValidatedString(string: model.id)]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, autoHandleLoader: true, success: { (header, responseObj) in
            
            if let dictionary = responseObj as? [String : Any]
            {
                if let status = dictionary["status"] as? String, status.lowercased() == "success"
                {
                    CommonHandler.shared().currentNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "RedeemSuccessVC", storyboardName: Storyboard.HOME), animated: true)
                }
                else {
                    CommonAlert.shared().showAlert(message: CommonUtils.shared().getValidatedString(string: dictionary["message"]))
                }
            }
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
    }
}

extension RedeemVoucherVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        confirmVoucherService()
    }
}
