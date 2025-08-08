//
//  PHCardIntro12View.swift
//  Stashfin
//
//  Created by Mac Mini on 21/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

struct RowModel {
    let icon: String
    let text: String
}

class PHCardIntro12View: UIView {

    @IBOutlet var containerView: UIView!
    @IBOutlet weak var topImageView: UIImageView!
    @IBOutlet weak var topLabel: UILabel!
    @IBOutlet weak var stackView: UIStackView!

    func setProperties(iconName: String, heading: String = "", rowArray: [RowModel]) {
        topImageView.image = UIImage(named: iconName)
        
        topLabel.text = heading
        topLabel.font = CustomFont.shared().GETFONT_BOLD(20)

        for item in rowArray {
            let view: IntroRowView = .fromNib()
            stackView.addArrangedSubview(view)
            view.setProperties(iconName: item.icon, text: item.text)
        }
    }
}
