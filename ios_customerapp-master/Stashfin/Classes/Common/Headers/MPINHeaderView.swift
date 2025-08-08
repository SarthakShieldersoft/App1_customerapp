//
//  MPINHeaderView.swift
//  Stashfin
//
//  Created by Mac on 19/02/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit


class MPINHeaderView: UIView {
    private var titleLabel: UILabel!
    private var backButton: UIButton!
    private var rightMenuButton: UIButton!

    private let MENU_LOGIN_ID  = 1000
    private let MENU_SUPPORT_ID  = 1001

    private var bgView: UIView!
    
    
    override init(frame: CGRect) {
        super.init(frame: frame)
                
        bgView = UIView(frame: CGRect(x: 0, y: 0, width: self.frame.size.width, height: self.frame.size.height))
        bgView.backgroundColor = Color.DARK_RED
        self.addSubview(bgView)
        
        let margin: CGFloat = 5
        
        backButton = UIButton(frame: CGRect(x: margin, y: 0, width: 50, height: bgView.frame.size.height))
        backButton.setImage(UIImage(named: "back_arrow"), for: .normal)
        backButton.addTarget(self, action:#selector(backButtonAction(_:)), for: .touchUpInside)
        backButton.isHidden = true
        bgView.addSubview(backButton)
        
        let xCord = backButton.frame.origin.x+backButton.frame.size.width+10
        let menuButtonWidth: CGFloat = 40
        
        titleLabel = UILabel(frame: CGRect(x: xCord, y: 0, width: bgView.frame.size.width-xCord-margin-menuButtonWidth, height: bgView.frame.size.height))
        titleLabel.lineBreakMode = .byWordWrapping
        titleLabel.numberOfLines = 2
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLabel.textColor = .white
        titleLabel.isHidden = true
        bgView.addSubview(titleLabel)
        
        rightMenuButton = UIButton(frame: CGRect(x: bgView.frame.size.width - menuButtonWidth, y: 0, width: menuButtonWidth, height: bgView.frame.size.height))
        rightMenuButton.setImage(UIImage(named: "three_dots_white"), for: .normal)
        rightMenuButton.addTarget(self, action:#selector(menuButtonAction(_:)), for: .touchUpInside)
        rightMenuButton.isHidden = true
        bgView.addSubview(rightMenuButton)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setTitleWith(line1: String = "", showBack: Bool = true, showRightMenu: Bool = false, isWhiteHeader: Bool = false) {
        self.isHidden = false
        titleLabel.isHidden = false
        backButton.isHidden = !showBack
        rightMenuButton.isHidden = !showRightMenu

        if isWhiteHeader {
            bgView.backgroundColor = .white
            backButton.setImage(UIImage(named: "arrow_2"), for: .normal)
            rightMenuButton.setImage(UIImage(named: "three_dots_gray"), for: .normal)
            titleLabel.textColor = .black
            
            CommonHandler.shared().setStatusBarHeader(color: .white)
        }
        else {
            bgView.backgroundColor = Color.DARK_RED
            backButton.setImage(UIImage(named: "back_arrow"), for: .normal)
            rightMenuButton.setImage(UIImage(named: "three_dots_white"), for: .normal)
            titleLabel.textColor = .white
            
            CommonHandler.shared().setStatusBarHeader()
        }
        
        setTitleTextAndFrame(line1: line1)
    }
    
    private func setTitleTextAndFrame(line1: String) {
        
        var frame = titleLabel.frame
        titleLabel.text = line1
        
        if backButton.isHidden {
            frame.origin.x = 10
        }
        else {
            frame.origin.x = backButton.frame.origin.x+backButton.frame.size.width+10
        }
        
        titleLabel.frame = frame
    }
    
    @objc private func backButtonAction(_ sender: UIButton) {
        CommonHandler.shared().currentNavController.popViewController(animated: false)
    }
    
    @objc private func menuButtonAction(_ sender: UIButton) {
        
        let menuOptionArray: [ListModel] = [ListModel(title: "Login", itemID: MENU_LOGIN_ID),
                                            ListModel(title: "Support", itemID: MENU_SUPPORT_ID)]
        
        let st = UIStoryboard(name: Storyboard.SIMPLE_LIST, bundle: nil)
        
        if let vc = st.instantiateViewController(withIdentifier: "SimpleListVC") as? SimpleListVC {
            vc.setData(listArray: menuOptionArray, delegate: self, width: 120)
            
            if let popoverPresentationController = vc.popoverPresentationController {
                if let vc = CommonHandler.shared().currentNavController.viewControllers.last {
                    vc.resignFirstResponder()
                    vc.view.endEditing(true)
                }
                
                popoverPresentationController.permittedArrowDirections = .up
                popoverPresentationController.sourceView = sender
                popoverPresentationController.sourceRect = sender.bounds
                popoverPresentationController.delegate = self
                CommonHandler.shared().currentNavController.present(vc, animated: true, completion: nil)
            }
        }
    }
}

extension MPINHeaderView: SimpleListVCDelegate {
    
    func selectedListOption(item: ListModel) {
        
        DispatchQueue.main.async {
            
            CommonHandler.shared().currentNavController.dismiss(animated: true) {
                
                if item.itemID == self.MENU_LOGIN_ID {
                    self.backButtonAction(self.backButton)
                }
                else if item.itemID == self.MENU_SUPPORT_ID {                    
                    if let url = URL(string: ServiceUrl.MAIN_WEB_URL + "contact-us") {
                        UIApplication.shared.open(url, options: [:])
                    }
                }
            }
        }
    }
}

extension MPINHeaderView: UIPopoverPresentationControllerDelegate {
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func popoverPresentationControllerShouldDismissPopover(_ popoverPresentationController: UIPopoverPresentationController) -> Bool {
        return true
    }
}
