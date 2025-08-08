//
//  IMPSSuccessVC.swift
//  Stashfin
//
//  Created by Mac on 17/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


public struct IMPSOptions { // The structure used to display the controller
    public var title: String!
    public var subtitle: String!
    public var buttonTitle: String!
    public var logoImage: String!
    public var onButtonAction: onButtonCallback?
    public init() {}
}

class IMPSSuccessVC: UIViewController {
    
    @IBOutlet weak var logoImageView: UIImageView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var staticLabel2: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var options: IMPSOptions!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        setupView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CallBack_Current_Screen.shared.screenName = Callback_ScreenNames.LOC_DONE_PAGE.rawValue
        CommonHandler.shared().showFloatingButton()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        CallBack_Current_Screen.shared.screenName = ""
        CommonHandler.shared().showFloatingButton()
    }
    
    func setData(config: IMPSOptions) {
        self.options = config
    }
    
    private func setupView() {
        logoImageView.image = UIImage(named: self.options.logoImage)

        staticLabel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(26)
        staticLabel1.text = self.options.title
        
        staticLabel2.font = CustomFont.shared().GETFONT_REGULAR(17)
        staticLabel2.text = self.options.subtitle

        self.buttonView.setProperties(nextBtnTitle: self.options.buttonTitle, delegate: self)
    }
}

extension IMPSSuccessVC: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        self.options.onButtonAction?()
    }
}

