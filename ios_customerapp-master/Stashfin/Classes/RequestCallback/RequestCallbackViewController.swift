//
//  RequestCallbackViewController.swift
//  Stashfin
//
//  Created by Kethan on 10/03/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit
import YMChat

class RequestCallbackViewController: UIViewController {

    let viewModel = RequestCallbackViewModel()
    @IBOutlet private weak var containerView: UIView!

    @IBOutlet private weak var callBackView: UIView!
    @IBOutlet private weak var callBackCloseBtn: UIButton!
    @IBOutlet private weak var requestCallbackBtn: UIButton!

    @IBOutlet private weak var willCallYouView: UIView!
    @IBOutlet private weak var willCallYouCloseBtn: UIButton!
    @IBOutlet private weak var willCallDescriptionLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        configure()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CommonHandler.shared().showFloatingButton(hide: true)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CommonHandler.shared().showFloatingButton()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        containerView.round(corners: [.topLeft,.topRight], cornerRadius: 30)
        containerView.setShadow(radius: 30)
    }
}

private extension RequestCallbackViewController {
    func configure() {
        viewModel.callBackDescription.bind(to: willCallDescriptionLabel.reactive.text)
        viewModel.callBackViewHidden.bind(to: callBackView.reactive.isHidden)
        viewModel.callBackViewHidden.map{!$0}.bind(to: willCallYouView.reactive.isHidden)
        requestCallbackBtn.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            me.viewModel.onTapCallback()
        }
        viewModel.openChatBot.bind(to: self) { me, val in
            if val {
                CommonHandler.shared().configureChatBot()
            }
        }
        callBackCloseBtn.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            self.dismiss(animated: true, completion: nil)
        }
        willCallYouCloseBtn.reactive.controlEvents(.touchUpInside).bind(to: self) { me, _ in
            self.dismiss(animated: true, completion: nil)
        }
        viewModel.showLoader.bind(to: self) { me, val in
            if val {
                MRProgressOverlayView.showOverlayAdded(to: self.view, animated: true)
            } else {
                MRProgressOverlayView.dismissOverlay(for: self.view, animated: true)
            }
        }
    }
}
