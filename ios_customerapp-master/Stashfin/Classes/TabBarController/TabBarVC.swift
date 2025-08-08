//
//  TabBarVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 31/07/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class TabBarVC: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    
    private func doInitialConfigurations(){
        
        let homeItem = UITabBarItem()
        homeItem.title = "Home"
        homeItem.image = UIImage(named: "homeTab")
        homeItem.tag = 1
        var homeVC = UIViewController()
        
        homeVC = CommonUtils.shared().intializeViewController(vcIdentifier: "homeNavigationController", storyboardName: Storyboard.HOME)
        homeVC.tabBarItem = homeItem
        
        let rewardsClubItem = UITabBarItem()
        rewardsClubItem.title = "Rewards Club"
        rewardsClubItem.image = UIImage(named: "rewards_Icon")
        rewardsClubItem.tag = 2
        
        let rewardsVC = CommonUtils.shared().intializeViewController(vcIdentifier: "loyalityNavigationController", storyboardName: Storyboard.HOME)
        self.sideMenuViewController.hideViewController()
        
        rewardsVC.tabBarItem = rewardsClubItem
        
        self.viewControllers = [homeVC ,rewardsVC]
        self.tabBarController?.selectedIndex = 0
    }
    
}
