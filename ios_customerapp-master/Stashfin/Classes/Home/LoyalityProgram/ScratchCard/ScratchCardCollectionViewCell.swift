//
//  ScratchCardCollectionViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 02/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ScratchCardCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak private var imgView : UIImageView!
    
    func setProperties(){
        imgView.setCornerRadius(radius: 15)
    }
    
}
