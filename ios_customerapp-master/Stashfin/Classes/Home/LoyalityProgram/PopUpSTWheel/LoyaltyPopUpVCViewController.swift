//
//  LoyaltyPopUpVCViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 13/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit
import Lottie

class LoyaltyPopUpVCViewController: UIViewController {
    @IBOutlet weak private var crossButton : UIButton!
    @IBOutlet weak private var bgImgView : UIImageView!
    @IBOutlet weak private var subTitleLbl : UILabel!
    @IBOutlet weak private var titleLbl : UILabel!
    @IBOutlet weak private var popUpView : UIView!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        CommonHandler.shared().startAnimation(baseView: self.view)
    }

    func configureView(titleText : String? , subtitleText : NSMutableAttributedString?){
        titleLbl.text = titleText
        subTitleLbl.attributedText = subtitleText
    }
    
     func doInitialConfigurations() {
        popUpView.setCornerRadius(radius: 10)
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(25)
        titleLbl.textColor = UIColor.white
        subTitleLbl.textColor = UIColor.white
    }
    
    @IBAction func cancelButtonAction(sender : UIButton){
        dismiss(animated: true, completion: nil)
    }
}

extension UIImage {
    func alpha(_ value:CGFloat) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        draw(at: CGPoint.zero, blendMode: .normal, alpha: value)
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return newImage!
    }
}

