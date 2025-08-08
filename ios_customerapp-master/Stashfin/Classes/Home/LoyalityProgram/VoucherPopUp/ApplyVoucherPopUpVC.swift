//
//  ApplyVoucherPopUpVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol ApplyVoucherPopUpVCDelegate {
    func submitAction(tag : Int?)
}


class ApplyVoucherPopUpVC: UIViewController {
    
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var subTitleLbl : UILabel!
    @IBOutlet weak var buttonView : NextButtonView!
    @IBOutlet weak var popUpView : UIView!
    
    private var model: ChooseVoucherVC.VoucherModel!
    private var delegate : ApplyVoucherPopUpVCDelegate?
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(20)
        subTitleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        titleLbl.text = "Amazon Voucher"
        subTitleLbl.text = "Are you sure you want to redeem your points against this voucher?"
        buttonView.setProperties(nextBtnTitle: "Confirm", delegate: self)
        popUpView.round(corners: [.topLeft,.topRight], cornerRadius: 10)
    }
    
    @IBAction func cancelButtonAction(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }
    
    @IBAction func bgButtonAction(_ sender: Any) {
        dismiss(animated: true, completion: nil)
    }

    func setData(model: ChooseVoucherVC.VoucherModel ) {
        self.model = model
        titleLbl.text = model.name
    }
    
    private func confirmVoucherService() {
        
        CommonHandler.shared().currentNavController.dismiss(animated: true, completion: nil)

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

extension ApplyVoucherPopUpVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        confirmVoucherService()
    }
}
