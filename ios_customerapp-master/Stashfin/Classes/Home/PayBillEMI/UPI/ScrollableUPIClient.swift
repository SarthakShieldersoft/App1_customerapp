//
//  ScrollableUPIClient.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 02/01/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class ScrollableUPIClient: UIView {
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var UPIClientsStackView: UIStackView!
    @IBOutlet weak var topLbl: UILabel!
    
    func setProperties(list: [UPIModel.ModeData]) {
        var upiText = ""
        
        if !list.isEmpty {
            upiText = "Please enter "
            
            for (index, obj) in list.enumerated() {
                
                if obj.status == 1 {
                    upiText += CommonUtils.shared().getValidatedString(string: obj.title).capitalized

                    if index == list.count - 2 {
                        upiText += " or "
                    }
                    else if index < list.count - 2 {
                        upiText += ", "
                    }
                }
                
                let imageView = UPIClientView()
                imageView.setProperties(image: obj.image ?? "", title: obj.title ?? "", status: obj.status ?? 0)
                UPIClientsStackView.addArrangedSubview(imageView)
            }
            
            upiText += " ID"
        }
           
        topLbl.text = upiText
        topLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)

        cardView.setShadow()
        cardView.layer.cornerRadius = 10
    }
}
