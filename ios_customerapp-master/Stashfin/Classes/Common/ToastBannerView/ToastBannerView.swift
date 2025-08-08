//
//  ToastBannerView.swift
//  Stashfin
//
//  Created by iMac on 08/02/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ToastBannerView: UIView {
    
    @IBOutlet weak var warningLabel: UILabel!
    @IBOutlet weak var warningImage: UIImageView!
        
    private let MAX_NO_OF_LINE  = 2
    private let ROW_HEIGHT = CGFloat(35)
    private var yCord: CGFloat = 0.0
    private(set) var isVisible = false
    
    func setProperties() {

        // Do any additional setup after loading the view.
        self.backgroundColor = .black

        yCord = AppDelegate.instance.window!.bounds.size.height - (AppDelegate.instance.getBottomPadding())
        
        self.frame = CGRect(x: 0, y: yCord, width: AppDelegate.instance.window!.bounds.size.width, height: 0)
        
        warningLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        warningLabel.numberOfLines = MAX_NO_OF_LINE
        warningLabel.textColor = .white
        warningLabel.lineBreakMode = .byWordWrapping
        
        warningImage.image = UIImage(named: "exclamationMark")
    }
    
    func showPopup(title: String) {
          
        isVisible = true
        warningLabel.text = title
        
        let lblHeight = CommonUtils.shared().getValidatedString(string: warningLabel.text).heightOfStringWithWidth(width: warningLabel.frame.width, font: warningLabel.font)
        
        let finalHeight = (lblHeight > ROW_HEIGHT) ? CGFloat(MAX_NO_OF_LINE)*ROW_HEIGHT : ROW_HEIGHT
        
        yCord = AppDelegate.instance.window!.bounds.size.height - (AppDelegate.instance.getBottomPadding() + finalHeight)

        // update frame
        self.frame = CGRect(x: self.frame.origin.x, y: yCord + 150, width: self.frame.width, height: finalHeight)

        UIView.animate(withDuration: 0.3, animations: { () -> Void in
            self.alpha = 1
            self.frame.origin.y -= 150
        })
    }
    
    func closePopup(message: String = "") {
        
        if !message.isEmpty {
            warningLabel.text = message
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + (message.isEmpty ? 0.0 : 2.0)) {

            UIView.animate(withDuration: 0.3, animations: {
                self.frame.origin.y += 150
                
            }) { (completed) in
                if completed {
                    self.alpha = 0
                    self.isVisible = false
                }
            }
        }
    }
}
