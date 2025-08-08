//
//  AddressVerificationVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 25/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class AddressVerificationVC: UIViewController {
    
    @IBOutlet weak var staticLbl1: UILabel!
    @IBOutlet weak var staticLbl2: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var cardImgView: UIImageView!

    let model = AddressVerificationViewModel()
    private var urlType: URLType!
        
    override func viewDidLoad() {
        super.viewDidLoad()
        
        #if SENTINEL
        cardImgView.image = UIImage(named:"army_card")
        #endif

        setUpView()
        setContent()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showRightMenu: true, showReferIcon: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    func setData(urlType: URLType) {
        self.urlType = urlType
    }

    private func setUpView(){
        view.backgroundColor = .white
        staticLbl1.font = CustomFont.shared().GETFONT_BOLD(22)
        staticLbl2.font = CustomFont.shared().GETFONT_REGULAR(17)
    }
    
    private func setContent(){
        buttonView.setProperties(nextBtnTitle: model.avDataModel.buttonText, delegate: self)
        staticLbl1.text = model.avDataModel.staticText1
        staticLbl2.text = model.avDataModel.staticText2
    }
}

//MARK : NextButtonDelegate
extension AddressVerificationVC : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        model.pushViewController(urlType: self.urlType)
    }
}
