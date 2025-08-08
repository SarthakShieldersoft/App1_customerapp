//
//  RPDPopUp.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 31/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit


class RPDPopUp: UIView {
    
    @IBOutlet weak var RPDClientsStackView: UIStackView!
    @IBOutlet weak var popUpView: UIView!
    @IBOutlet weak var topLbl: UILabel!
    
    private var upiLink = ""
    private var upiID = ""

    func setProperties(upiLink: String, upiID: String) {
        self.upiLink = upiLink
        self.upiID = upiID

        topLbl.text = "Open with"
        topLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(17)
         
        if UIApplication.shared.canOpen(URL(string: "paytm://")!) {
            let imageView = RPDClientView()
            imageView.setProperties(image: "upi_icon_Paytm", title: "Paytm", tag: 1001, delegate: self)
            RPDClientsStackView.addArrangedSubview(imageView)
        }
        if UIApplication.shared.canOpen(URL(string: "gpay://")!) {
            let imageView = RPDClientView()
            imageView.setProperties(image: "upi_icon_GPay", title: "Google Pay", tag: 1002, delegate: self)
            RPDClientsStackView.addArrangedSubview(imageView)
        }
        if UIApplication.shared.canOpen(URL(string: "phonepe://")!) {
            let imageView = RPDClientView()
            imageView.setProperties(image: "upi_icon_PhonePe", title: "PhonePe", tag: 1003, delegate: self)
            RPDClientsStackView.addArrangedSubview(imageView)
        }
        if UIApplication.shared.canOpen(URL(string: "mobikwik://")!) {
            let imageView = RPDClientView()
            imageView.setProperties(image: "upi_icon_Mobikwik", title: "Mobikwik", tag: 1004, delegate: self)
            RPDClientsStackView.addArrangedSubview(imageView)
        }
        if UIApplication.shared.canOpen(URL(string: "upi://")!) {
            let imageView = RPDClientView()
            imageView.setProperties(image: "upi_icon", title: "UPI App", tag: 1005, delegate: self)
            RPDClientsStackView.addArrangedSubview(imageView)
        }
    }
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        popUpView.layer.masksToBounds = true
        popUpView.layer.cornerRadius = 15
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func showPopup() {
        
        popUpView.alpha = 0
        
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
}

extension RPDPopUp: RPDClientViewDelegate {
    func upiButtonAction(tag: Int) {
        
//    https://developers.google.com/pay/india/api/ios/in-app-payments
        
        if let formattedURL = self.upiLink.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            
            let url = formattedURL.replacingOccurrences(of: "upi://", with: "upi/")
            
            if tag == 1001 {
                UIApplication.shared.open(URL(string: "paytm://\(url)")!)
            }
            else if tag == 1002 {
                UIApplication.shared.open(URL(string: "gpay://\(url)")!)
            }
            else if tag == 1003 {
                UIApplication.shared.open(URL(string: "phonepe://\(url)")!)
            }
            else if tag == 1004 {
                UIApplication.shared.open(URL(string: "mobikwik://\(url)")!)
            }
            else if tag == 1005 {
                //Any UPI app - randomly opens any UPI installed application (whatsApp in my case and if whatsApp isn't installed, it opened PayTM)
                UIApplication.shared.open(URL(string: formattedURL)!)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                DispatchQueue.main.async {
                    self.removeFromSuperview()

                    let st = UIStoryboard(name: Storyboard.USERJ2, bundle: nil)
                    
                    if let vc = st.instantiateViewController(withIdentifier: "RPDPaymentConfirmationVC") as? RPDPaymentConfirmationVC {
                        vc.setData(upiID: self.upiID)
                        CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
                    }
                }
            }
        }
    }
}
