//
//  NoSimAlertViewController.swift
//  Stashfin
//
//  Created by Kethan on 26/04/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class NoSimAlertViewController: UIViewController {

    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet private weak var okButton:UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

        configure()
    }
    
}

private extension NoSimAlertViewController {
    func configure() {
        titleLbl.text = "No SIM card found in mobile"
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(22)
        subtitleLbl.text = "We could not find any sim in your mobile, Please make sure sim is available in your mobile"
        subtitleLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
        okButton.setTitle("OK", for: .normal)
        okButton.setRoundButtonProperties()
        okButton.reactive.controlEvents(.touchUpInside).bind(to: self) { me, val in
            me.dismiss(animated: true, completion: nil)
        }
    }
}
