//
//  CommonIntroView.swift
//  Stashfin
//
//  Created by Mac on 18/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class CommonIntroView: UIView {
    @IBOutlet weak var imgViewIntro: UIImageView!
    @IBOutlet weak var titleIntro: UILabel!
    @IBOutlet weak var containerView: UIView!
    
    func setProperties(title: String, line1: String, line2 : String = "", imageName: String, showShadowCorner: Bool = true, textAlignment: NSTextAlignment = .left) {
                
        if imageName.contains(".gif") {
            if let url = Bundle.main.url(forResource: imageName.replacingOccurrences(of: ".gif", with: ""), withExtension: "gif") {
                do {
                    imgViewIntro.image = UIImage.sd_animatedGIF(with: try Data(contentsOf: url, options: []))
                }
                catch {}
            }
        }
        else {
            imgViewIntro.image = UIImage(named: imageName)
        }
        
        if showShadowCorner {
            imgViewIntro.layer.cornerRadius = 10

            containerView.setShadow()
            containerView.layer.cornerRadius = 10
            
            containerView.backgroundColor = .white
        }
        else {
            containerView.backgroundColor = .clear
        }

        let attributedString = NSMutableAttributedString()
                
        attributedString.append(NSAttributedString(string: CommonUtils.shared().getValidatedString(string: title),
                                                          attributes: [.font: CustomFont.shared().GETFONT_BOLD(20),
                                                                       .foregroundColor: Color.DARK_RED]))
        
        attributedString.append(NSAttributedString(string: "\n\n\(line1)",
                                                            attributes:[.font: CustomFont.shared().GETFONT_REGULAR(17)]))
        
        attributedString.append(NSAttributedString(string: "\n\n\n\(line2)",
                                                   attributes: [.font:CustomFont.shared().GETFONT_ITALIC(16)]))

        titleIntro.attributedText = attributedString
        titleIntro.textAlignment = textAlignment
    }
}
