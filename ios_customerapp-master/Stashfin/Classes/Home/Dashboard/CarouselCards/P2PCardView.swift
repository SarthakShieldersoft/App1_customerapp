//
//  P2PCardView.swift
//  Stashfin
//
//  Created by Kethan on 01/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


class P2PCardView: UIView {

    public typealias onClickCallback = (_ isSuccess: Bool?) -> ()

    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    private var onClick: onClickCallback?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }

    private func commonInit() {
        Bundle.main.loadNibNamed("P2PCardView", owner: self, options: nil)
        containerView.fixInView(self)
    }

    func setProperties(cardImageName: String? = nil, cardImageUrl: String? = nil, onClick: onClickCallback?) {
        self.onClick = onClick
        cardImageView.backgroundColor = .white
        
        if let name = cardImageName {
            cardImageView.image = UIImage(named: name)
        }
        
        if let url = cardImageUrl {
            cardImageView.sd_setImage(with: URL(string: url), completed: nil)
        }
    }

    @IBAction func nextButtonClicked(_ sender: Any) {
        self.onClick?(true)
    }
}
