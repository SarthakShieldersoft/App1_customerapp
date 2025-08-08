//
//  MenuRootVC.swift
//  Stashfin
//
//  Created by Mac on 21/04/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class MenuRootVC: RESideMenu {

    override func loadView() {
        super.loadView()
        
        CommonHandler.shared().setStatusBarHeader(color: .white)

        self.contentViewShadowColor = .white
        self.contentViewInPortraitOffsetCenterX = AppDelegate.instance.window!.frame.size.width*0.25
        self.contentViewShadowEnabled = true
        self.parallaxEnabled = false
        self.scaleContentView = false
        self.scaleMenuView = false
        self.panGestureEnabled = true

        let st = UIStoryboard(name: Storyboard.HOME, bundle: nil)
        self.contentViewController = st.instantiateViewController(withIdentifier: "contentViewController")
        self.leftMenuViewController = st.instantiateViewController(withIdentifier: "MenuVC")
        
        CommonHandler.shared().homeNavController = self.contentViewController as? UINavigationController
        CommonHandler.shared().currentNavController = CommonHandler.shared().homeNavController
        CommonHandler.shared().leftMenuVC = self.leftMenuViewController

        CommonHandler.shared().removeHeaderView()
        CommonHandler.shared().removeHeaderHomeView()
        CommonHandler.shared().createHeaderHomeView()
    }
}
