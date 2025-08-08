//
//  WebPagePopup.swift
//  Stashfin
//
//  Created by Mac on 22/01/21.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class WebPagePopup: UIView {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var webView: WKWebView!

    private var delegate: CustomPopupDelegate?
    
    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    func setProperties(url: URL, title: String) {
        self.webView.load(URLRequest(url: url))
    }

    func showPopup() {
        
        self.alpha = 1
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.alpha = 0
        delegate?.closeButtonAction?(tag: self.tag)
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
}
