//
//  RedeemStashCashVC.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RedeemStashCashVC: UIViewController {
    
    @IBOutlet weak var segmentedControlBGView: UIView!
    @IBOutlet private weak var segmentedControl: UISegmentedControl!
    @IBOutlet private weak var containerView: UIView!
    @IBOutlet weak var noDataLabel: UILabel!

    @IBOutlet weak var stashCoinLbl: UILabel!
    @IBOutlet weak var stashCashView: UIView!
    @IBOutlet weak var headerView: UIView!

    private var emiRedeem = false
    private var voucherRedeem = false
    private var totalPoints: String?

    private lazy var chooseVoucherVC: ChooseVoucherVC = {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "ChooseVoucherVC", storyboardName: Storyboard.HOME) as! ChooseVoucherVC
        vc.setData(parentVC: self, showBack: false)
        self.add(asChildViewController: vc)
        return vc
    }()
    
    private lazy var payBillEMIVC: PayBillEMIVC = {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "PayBillEMIVC", storyboardName: Storyboard.HOME) as! PayBillEMIVC
        vc.setData(isFromLoyalty: true)
        self.add(asChildViewController: vc)
        return vc
    }()
    
    private lazy var payNowVC: PayNowVC = {
        let vc = CommonUtils.shared().intializeViewController(vcIdentifier: "PayNowVC", storyboardName: Storyboard.PAY_NOW) as! PayNowVC
        vc.setData(isFromLoyalty: true)
        self.add(asChildViewController: vc)
        return vc
    }()
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.setTitleWith(showBack: true, showMenu: false, showRightMenu: true, showNotificationIcon: true, showReferIcon: false, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(showBack: true, isTransparentHeader: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().headerHomeView {
            header.isHidden = true
        }
        else if let header = CommonHandler.shared().journeyHeaderView{
            header.isHidden = true
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        view.backgroundColor = Color.LIGHTER_GRAY
        
        segmentedControl.addTarget(self, action: #selector(RedeemStashCashVC.indexChanged(_:)), for: .valueChanged)
        segmentedControl.backgroundColor = UIColor.white
        segmentedControl.layer.borderColor = UIColor.black.cgColor
        
        if #available(iOS 13.0, *) {
            segmentedControl.selectedSegmentTintColor = UIColor.black
        }
        
        segmentedControl.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: UIColor.white], for: .selected)
        segmentedControl.layer.borderWidth = 1
        segmentedControl.setTitle("Redeem Against EMI", forSegmentAt: 0)
        segmentedControl.setTitle("Get Voucher", forSegmentAt: 1)
        segmentedControl.setCornerRadius()
        
        headerView.setShadow()
        headerView.backgroundColor = UIColor.white
        
        stashCashView.backgroundColor = UIColor.white
        stashCashView.setCornerRadius(radius: 15)
        stashCashView.setShadow()
        
        noDataLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        noDataLabel.text = "No Data Found"
        noDataLabel.isHidden = true

        if let _ = CommonHandler.shared().journeyHeaderView {
            segmentedControlBGView.isHidden = true

            if voucherRedeem == true {
                segmentedControl.selectedSegmentIndex = 1
                indexChanged(segmentedControl)
            }
            else {
                containerView.isHidden = true
                noDataLabel.isHidden = false
            }
        }
        else {
            if emiRedeem == true && voucherRedeem == false {
                segmentedControl.selectedSegmentIndex = 0
                indexChanged(segmentedControl)
                segmentedControlBGView.isHidden = true
            }
            else if emiRedeem == false && voucherRedeem == true {
                segmentedControl.selectedSegmentIndex = 1
                indexChanged(segmentedControl)
                segmentedControlBGView.isHidden = true
            }
            else if emiRedeem == true && voucherRedeem == true {
                segmentedControl.selectedSegmentIndex = 0
                indexChanged(segmentedControl)
            }
            else if emiRedeem == false && voucherRedeem == false {
                segmentedControlBGView.isHidden = true
                containerView.isHidden = true
                noDataLabel.isHidden = false
            }
        }

        setTotalPoints()
    }
    
    func setData(points: String?, emiRedeem: Bool?, voucherRedeem: Bool?){
        self.emiRedeem = emiRedeem ?? false
        self.voucherRedeem = voucherRedeem ?? false
        self.totalPoints = points
    }
    
    private func setTotalPoints() {
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "Stashcash : ", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        
        if let stashCash = self.totalPoints {
            fullAttributedString.append(NSAttributedString(string: stashCash, attributes: [.font: CustomFont.shared().GETFONT_BOLD(25)]))
        }
        else {
            fullAttributedString.append(NSAttributedString(string: "0", attributes: [.font: CustomFont.shared().GETFONT_BOLD(25)]))
        }
        stashCoinLbl.attributedText = fullAttributedString
    }
    
    @objc func indexChanged(_ sender: UISegmentedControl) {
        
        if segmentedControl.selectedSegmentIndex == 0 {
            remove(asChildViewController: chooseVoucherVC)
            
            if FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .payment_new_ios) == true {
                add(asChildViewController: payNowVC)
            }
            else {
                add(asChildViewController: payBillEMIVC)
            }
        }
        else {
            if FirebaseRemoteConfigManager.sharedInstance.bool(forKey: .payment_new_ios) == true {
                remove(asChildViewController: payNowVC)
            }
            else {
                remove(asChildViewController: payBillEMIVC)
            }
            
            add(asChildViewController: chooseVoucherVC)
        }
    }
    
    private func add(asChildViewController viewController: UIViewController) {
        // Add Child View Controller
        addChild(viewController)
        
        // Add Child View as Subview
        containerView.addSubview(viewController.view)
        // Configure Child View
        viewController.view.frame = containerView.bounds
        viewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // Notify Child View Controller
        viewController.didMove(toParent: self)
    }
    
    private func remove(asChildViewController viewController: UIViewController) {
        // Notify Child View Controller
        viewController.willMove(toParent: nil)
        
        // Remove Child View From Superview
        viewController.view.removeFromSuperview()
        
        // Notify Child View Controller
        viewController.removeFromParent()
    }
    
    @IBAction func backButtonAction(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }
}




