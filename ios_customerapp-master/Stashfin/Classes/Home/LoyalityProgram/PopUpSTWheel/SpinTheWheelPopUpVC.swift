//
//  SpinTheWheelPopUpVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit


protocol SpinTheWheelPopUpVCDelegate{
    func submitAction(tag : Int)
}
class SpinTheWheelPopUpVC: UIViewController {
    
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var staticLabel1: UILabel!
    @IBOutlet weak var radioButtonView1: RadioButtonView!
    @IBOutlet weak var radioButtonView2: RadioButtonView!
    @IBOutlet weak var radioButtonView3: RadioButtonView!
    @IBOutlet weak var radioButtonView4: RadioButtonView!
    @IBOutlet weak var buttonView: NextButtonView!
    @IBOutlet weak var headerImageView: UIImageView!
    @IBOutlet weak var bgButton: UIButton!
    
    private var delegate : SpinTheWheelPopUpVCDelegate?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitiallConfigurations()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        popupView.round(corners: [.topLeft,.topRight], cornerRadius: 10)
    }

    private func doInitiallConfigurations(){
        staticLabel1.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
    }
    
    func setProperties(title: String?, delegate: SpinTheWheelPopUpVCDelegate,headerImage : String ,isSpinEnable : Bool = true ,tag: Int = 100) {
        self.delegate = delegate
        staticLabel1.text = title
        radioButtonView1.setProperties(title: "Collect at least 150 Stashcash", delegate: self)
        radioButtonView2.setProperties(title: "Use some Stashcash to Spin the Wheel.", delegate: self)
        radioButtonView3.setProperties(title: "You can spin the wheel one time in a\ngame.", delegate: self)
        radioButtonView4.setProperties(title: "Once you have played the game, you will\nbe eligible to play again with your next Stashfin loan", delegate: self)
        radioButtonView1.setButtonState(isSelected: true)
        radioButtonView2.setButtonState(isSelected: true)
        radioButtonView3.setButtonState(isSelected: true)
        radioButtonView4.setButtonState(isSelected: true)
        if !headerImage.isEmpty {
            headerImageView.image = UIImage(named: headerImage)
        }

        buttonView.setProperties(nextBtnTitle: "Play Now", delegate: self, tag: 4001, isEnabled: isSpinEnable)
    }
    
    @IBAction func closeButtonClicked(_ sender: Any) {
        dismiss(animated: true, completion: nil)
        
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        dismiss(animated: true, completion: nil)
        
    }
}

extension SpinTheWheelPopUpVC: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        dismiss(animated: false, completion: nil)
        delegate?.submitAction(tag: tag)
    }
}

extension SpinTheWheelPopUpVC: RadioButtonDelegate {
    func selectedRadioButton(view: RadioButtonView) {
       
    }
}
